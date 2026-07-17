@Tags(['logic'])
import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/career_path/domain/entities/research_policy.dart';
import 'package:careercraft/features/career_path/domain/entities/evidence_packet.dart';
import 'package:careercraft/features/career_path/domain/services/evidence_curator.dart';

import 'package:careercraft/features/career_path/data/local/isar_storage_repository.dart';

void main() {
  group('ResearchPolicy Tests', () {
    test('resolves from valid type name', () {
      final policy = ResearchPolicy.fromTypeName('deep');
      expect(policy.type, ResearchPolicyType.deep);
      expect(policy.maxQueries, 5);
      expect(policy.enableReranking, isTrue);
    });

    test('falls back to direct on null or invalid type name', () {
      final policyNull = ResearchPolicy.fromTypeName(null);
      expect(policyNull.type, ResearchPolicyType.direct);

      final policyInvalid = ResearchPolicy.fromTypeName('nonexistent_policy');
      expect(policyInvalid.type, ResearchPolicyType.direct);
    });
  });

  group('EvidenceCurator Tests', () {
    late EvidenceCurator curator;

    setUp(() {
      curator = EvidenceCurator();
    });

    test('cleans and curates raw search results successfully', () {
      final rawResults = [
        {
          'title': 'Flutter Docs',
          'url': 'https://flutter.dev/docs',
          'content': 'Welcome to Flutter. Visit https://flutter.dev for more.'
        },
        {
          'title': 'Flutter Docs Duplicate',
          'url': 'https://flutter.dev/docs-alt',
          'content': 'Welcome to Flutter. Visit https://flutter.dev for more.' // Duplicate content key
        },
        {
          'title': 'Github Example',
          'url': 'https://github.com/flutter/samples',
          'content': 'Check github.com/flutter/samples for project guides.'
        }
      ];

      final packet = curator.curate(rawResults);

      expect(packet.items.length, 2);
      expect(packet.items[0].title, 'Flutter Docs');
      expect(packet.items[0].sourceDomain, 'flutter.dev');
      // Verify link and domain were stripped/replaced
      expect(packet.items[0].content, contains('[link]'));
      expect(packet.items[0].content, isNot(contains('https://flutter.dev')));

      expect(packet.items[1].title, 'Github Example');
      expect(packet.items[1].sourceDomain, 'github.com');
      expect(packet.items[1].content, contains('[domain]'));
      expect(packet.items[1].content, isNot(contains('github.com')));
    });

    test('toIntelligenceBlock produces formatted XML block', () {
      final packet = EvidencePacket(items: [
        const EvidenceItem(
          title: 'Dart Docs',
          sourceDomain: 'dart.dev',
          content: 'Dart is client-optimized.'
        )
      ]);

      final block = packet.toIntelligenceBlock();
      expect(block, contains('<MARKET_INTELLIGENCE>'));
      expect(block, contains('Source: Dart Docs (dart.dev)'));
      expect(block, contains('Dart is client-optimized.'));
      expect(block, contains('</MARKET_INTELLIGENCE>'));
    });
  });

  group('ChatSerialization Tests', () {
    test('serialize converts history list to JSON string list', () {
      final history = [
        {'role': 'user', 'content': 'Hello, coach!'},
        {'role': 'assistant', 'content': 'Hello! How can I help you today?'},
      ];
      final serialized = ChatSerialization.serialize(history);
      expect(serialized.length, 2);
      expect(serialized[0], contains('"role":"user"'));
      expect(serialized[0], contains('"content":"Hello, coach!"'));
    });

    test('deserialize decodes valid JSON message list', () {
      final messages = [
        '{"role":"user","content":"Hello, coach!"}',
        '{"role":"assistant","content":"Hello!"}',
      ];
      final history = ChatSerialization.deserialize(messages);
      expect(history.length, 2);
      expect(history[0]['role'], 'user');
      expect(history[0]['content'], 'Hello, coach!');
    });

    test('deserialize handles legacy pipe-separated format gracefully', () {
      final legacyMessages = [
        'user|Hello, legacy coach!',
        'assistant|Hello! legacy response|with pipes',
      ];
      final history = ChatSerialization.deserialize(legacyMessages);
      expect(history.length, 2);
      expect(history[0]['role'], 'user');
      expect(history[0]['content'], 'Hello, legacy coach!');
      expect(history[1]['role'], 'assistant');
      expect(history[1]['content'], 'Hello! legacy response|with pipes');
    });

    test('deserialize does not crash on corrupt legacy message without pipe', () {
      final corruptMessages = [
        'user',
      ];
      final history = ChatSerialization.deserialize(corruptMessages);
      expect(history.length, 1);
      expect(history[0]['role'], 'user');
      expect(history[0]['content'], '');
    });
  });
}
