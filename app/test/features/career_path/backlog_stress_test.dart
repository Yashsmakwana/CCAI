import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/career_path/data/utils/llm_response_parser.dart';
import 'package:careercraft/features/career_path/data/utils/roadmap_schema_migrator.dart';
import 'package:careercraft/features/career_path/presentation/node_details_screen.dart';
import 'package:careercraft/features/career_path/presentation/interview_screen.dart';

void main() {
  group('LlmResponseParser Intense Stress Tests', () {
    test('Extra nested markdown fences', () {
      const raw = '````markdown\n```json\n{"key": "value"}\n```\n````';
      expect(LlmResponseParser.extractJson(raw), '{"key": "value"}');
    });

    test('Prose suffix and prefix with JSON brackets', () {
      const raw = 'The result is:\n{"id": 456} \nHope this helps!';
      expect(LlmResponseParser.extractJson(raw), '{"id": 456}');
    });

    test('Incomplete JSON string (no closing bracket)', () {
      // Incomplete JSON string should still locate braces if they exist, but fallback safely
      const raw = '{"id": 123';
      // extractJson extracts first '{' to last '}' - if last '}' doesn't exist, it should return full clean string
      expect(LlmResponseParser.extractJson(raw), '{"id": 123');
    });

    test('Array parser extraction with prose and spaces', () {
      const raw = 'Here are queries:\n[ "flutter widgets", "riverpod providers" ]\nEnd.';
      expect(LlmResponseParser.extractJsonArray(raw), '[ "flutter widgets", "riverpod providers" ]');
    });

    test('Array parser with nested square brackets', () {
      const raw = '```json\n[["deeply", "nested"]]\n```';
      expect(LlmResponseParser.extractJsonArray(raw), '[["deeply", "nested"]]');
    });

    test('Array parser when no brackets are found', () {
      const raw = 'No brackets here';
      expect(LlmResponseParser.extractJsonArray(raw), 'No brackets here');
    });

    test('Prose containing invalid JSON block followed by valid JSON block', () {
      const raw = '''
Some description here.
```json
{
  "invalid": 
}
```
Here is the correct payload:
```json
{
  "key": "correct"
}
```
''';
      expect(LlmResponseParser.extractJson(raw), '{\n  "key": "correct"\n}');
    });
  });

  group('RoadmapSchemaMigrator Intense Stress Tests', () {
    test('Migrate old deepDetail field to description', () {
      final input = {'title': 'Node Name', 'deepDetail': 'Long description details'};
      final output = RoadmapSchemaMigrator.migrate(input);
      expect(output['description'], 'Long description details');
      expect(output['title'], 'Node Name');
    });

    test('Preserve existing description if both are present', () {
      final input = {
        'title': 'Node Name',
        'description': 'Keep me',
        'deepDetail': 'Ignore me'
      };
      final output = RoadmapSchemaMigrator.migrate(input);
      expect(output['description'], 'Keep me');
    });

    test('Ensure missing tasks list gets default list', () {
      final input = <String, dynamic>{'title': 'Stage Name', 'tasks': null};
      final output = RoadmapSchemaMigrator.migrate(input);
      expect(output['tasks'], isA<List>());
    });

    test('Ensure list remains unchanged if already present', () {
      final input = <String, dynamic>{'tasks': ['task1', 'task2']};
      final output = RoadmapSchemaMigrator.migrate(input);
      expect(output['tasks'], ['task1', 'task2']);
    });

    test('Recursively migrate nested stages and nodes', () {
      final input = <String, dynamic>{
        'title': 'Career Path',
        'stages': [
          {
            'title': 'Stage 1',
            'nodes': [
              {
                'title': 'Node 1',
                'deepDetail': 'Deep dive info',
                'tasks': null
              }
            ]
          }
        ]
      };
      final output = RoadmapSchemaMigrator.migrate(input);
      final nodes = output['stages'][0]['nodes'] as List;
      final node = nodes[0] as Map<String, dynamic>;
      expect(node['description'], 'Deep dive info');
      expect(node['tasks'], isA<List>());
    });
  });

  group('ResearchReport Parser Intense Stress Tests', () {
    test('Completely empty or whitespace markdown', () {
      final report = ResearchReport.parse('   \n  \n ');
      expect(report.sections, isEmpty);
    });

    test('Prose with no headers at all', () {
      final report = ResearchReport.parse('This is just normal text with no headers.');
      expect(report.sections, isEmpty);
    });

    test('Headers with number prefixes and formatting', () {
      const raw = '''
### 1. Introduction
This is the intro section.
### 2. Core Concepts
These are concepts.
### Deep Dive Target
More details here.
''';
      final report = ResearchReport.parse(raw);
      expect(report.sections.length, 3);
      expect(report.sections[0].title, 'Introduction');
      expect(report.sections[0].content, 'This is the intro section.');
      expect(report.sections[1].title, 'Core Concepts');
      expect(report.sections[1].content, 'These are concepts.');
      expect(report.sections[2].title, 'Deep Dive Target');
      expect(report.sections[2].content, 'More details here.');
    });

    test('Multiple newlines and spacing inside sections', () {
      const raw = '''
### Concept Header
Line 1.

Line 2.
  - Bullet point
''';
      final report = ResearchReport.parse(raw);
      expect(report.sections.length, 1);
      expect(report.sections[0].title, 'Concept Header');
      expect(report.sections[0].content, 'Line 1.\n\nLine 2.\n  - Bullet point');
    });

    test('Content before the first header is captured as Overview', () {
      const raw = '''
Some introductory text to capture.
### Header One
Content here.
''';
      final report = ResearchReport.parse(raw);
      expect(report.sections.length, 2);
      expect(report.sections[0].title, 'Overview');
      expect(report.sections[0].content, 'Some introductory text to capture.');
      expect(report.sections[1].title, 'Header One');
      expect(report.sections[1].content, 'Content here.');
    });

    test('Headers with markdown formatting signs are cleaned', () {
      const raw = '''
### **Header Bold**
Content here.
### _Header Italic_
More content.
### `Header Code`
Final content.
''';
      final report = ResearchReport.parse(raw);
      expect(report.sections.length, 3);
      expect(report.sections[0].title, 'Header Bold');
      expect(report.sections[1].title, 'Header Italic');
      expect(report.sections[2].title, 'Header Code');
    });
  });

  group('ChatMessageParser Tests', () {
    test('No thought block present in message', () {
      const content = 'Hello, how can I help you today?';
      final parsed = ChatMessageParser.parse(content);
      expect(parsed.$1, isNull);
      expect(parsed.$2, 'Hello, how can I help you today?');
    });

    test('Valid thought block present in message', () {
      const content = '<thought>\nI need to check user background.\n</thought>\nWelcome! Tell me more.';
      final parsed = ChatMessageParser.parse(content);
      expect(parsed.$1, 'I need to check user background.');
      expect(parsed.$2, 'Welcome! Tell me more.');
    });

    test('Incomplete thought tags (no closing tag)', () {
      const content = '<thought>\nI need to check user background.\nWelcome! Tell me more.';
      final parsed = ChatMessageParser.parse(content);
      expect(parsed.$1, isNull);
      expect(parsed.$2, content);
    });
  });
}
