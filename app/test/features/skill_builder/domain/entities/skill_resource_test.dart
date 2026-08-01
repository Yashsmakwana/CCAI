import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/skill_builder/domain/entities/skill_resource.dart';

void main() {
  group('SkillResource Entity', () {
    const res1 = SkillResource(
      id: 'res-1',
      title: 'Flutter Documentation',
      url: 'https://docs.flutter.dev',
      snippet: 'Official Flutter docs',
      type: 'documentation',
      isRealtimeWebResult: false,
    );

    test('supports value equality and hash code', () {
      const res2 = SkillResource(
        id: 'res-1',
        title: 'Flutter Documentation',
        url: 'https://docs.flutter.dev',
        snippet: 'Official Flutter docs',
        type: 'documentation',
        isRealtimeWebResult: false,
      );

      expect(res1, equals(res2));
      expect(res1.hashCode, equals(res2.hashCode));
    });

    test('convenience getters provide backward compatibility', () {
      expect(res1.description, equals('Official Flutter docs'));
      expect(res1.isGrounded, isFalse);
    });

    test('copyWith updates specified fields', () {
      final updated = res1.copyWith(
        title: 'Updated Title',
        isRealtimeWebResult: true,
      );

      expect(updated.id, 'res-1');
      expect(updated.title, 'Updated Title');
      expect(updated.isRealtimeWebResult, isTrue);
      expect(updated.isGrounded, isTrue);
      expect(updated.snippet, 'Official Flutter docs');
    });

    test('toMap and fromMap perform accurate serialization roundtrip', () {
      final map = res1.toMap();
      final restored = SkillResource.fromMap(map);

      expect(restored, equals(res1));
      expect(restored.toJson(), equals(map));
    });

    test('fromMap handles fallback keys (description and isGrounded)', () {
      final map = {
        'id': 'res-2',
        'title': 'Dart Specs',
        'url': 'https://dart.dev',
        'description': 'Dart language tour',
        'type': 'article',
        'isGrounded': true,
      };

      final resource = SkillResource.fromMap(map);
      expect(resource.id, 'res-2');
      expect(resource.snippet, 'Dart language tour');
      expect(resource.isRealtimeWebResult, isTrue);
    });
  });
}
