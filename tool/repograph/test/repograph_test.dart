import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:repograph/repograph.dart';

void main() {
  group('Scanner', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('repograph_scanner_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('should find Dart files recursively, ignoring hidden/build/dart_tool/git', () {
      // Create some files
      File(p.join(tempDir.path, 'a.dart')).createSync();
      File(p.join(tempDir.path, 'lib', 'b.dart')).createSync(recursive: true);
      File(p.join(tempDir.path, 'build', 'c.dart')).createSync(recursive: true);
      File(p.join(tempDir.path, '.dart_tool', 'd.dart')).createSync(recursive: true);
      File(p.join(tempDir.path, '.git', 'e.dart')).createSync(recursive: true);
      File(p.join(tempDir.path, 'non_dart.txt')).createSync();

      final files = Scanner.scan(tempDir.path);
      final relativePaths = files.map((f) => p.relative(f.path, from: tempDir.path).replaceAll(r'\', '/')).toList();

      expect(relativePaths, unorderedEquals(['a.dart', 'lib/b.dart']));
      expect(relativePaths, isNot(contains('build/c.dart')));
      expect(relativePaths, isNot(contains('.dart_tool/d.dart')));
      expect(relativePaths, isNot(contains('.git/e.dart')));
      expect(relativePaths, isNot(contains('non_dart.txt')));
    });
  });

  group('Metadata Extractor', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('repograph_extractor_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('should extract metadata blocks and strip prefix correctly', () {
      final file = File(p.join(tempDir.path, 'test.dart'));
      file.writeAsStringSync('''
// Some normal comment
class Foo {
  /// @${'repograph'}
  /// version: 1
  /// node: FooClass
  /// type: class
  /// depends_on:
  ///   - Bar
  /// @${'end'}
  void method() {}
  
  /// @${'repograph'}
  /// version: 1
  /// node: FooMethod
  /// type: method
  /// @${'end'}
}
''');

      final blocks = MetadataExtractor.extract(file, 'test.dart');
      expect(blocks.length, equals(2));

      expect(blocks[0].startLine, equals(3));
      expect(blocks[0].endLine, equals(9));
      expect(blocks[0].content, equals(
        'version: 1\n'
        'node: FooClass\n'
        'type: class\n'
        'depends_on:\n'
        '  - Bar'
      ));

      expect(blocks[1].startLine, equals(12));
      expect(blocks[1].endLine, equals(16));
      expect(blocks[1].content, equals(
        'version: 1\n'
        'node: FooMethod\n'
        'type: method'
      ));
    });

    test('should throw on unterminated block', () {
      final file = File(p.join(tempDir.path, 'test_unterminated.dart'));
      file.writeAsStringSync('''
/// @${'repograph'}
/// version: 1
/// node: Foo
''');

      expect(
        () => MetadataExtractor.extract(file, 'test_unterminated.dart'),
        throwsA(isA<ValidationError>().having((e) => e.message, 'message', contains('Unterminated'))),
      );
    });

    test('should throw on invalid line inside block', () {
      final file = File(p.join(tempDir.path, 'test_invalid.dart'));
      file.writeAsStringSync('''
/// @${'repograph'}
/// version: 1
invalid line here without slash
/// @${'end'}
''');

      expect(
        () => MetadataExtractor.extract(file, 'test_invalid.dart'),
        throwsA(isA<ValidationError>().having((e) => e.message, 'message', contains('Invalid content inside'))),
      );
    });
  });

  group('Parser & Schema Validator', () {
    test('should parse valid block properties correctly', () {
      final block = ExtractedBlock(
        content: '''
version: 1
node: DefaultAICoachRepository
type: repository
depends_on:
  - SQLiteDatabase
owns:
  - Cache
implements:
  - AICoachRepository
invariants:
  - must be thread safe
tags:
  - db
  - offline
''',
        startLine: 1,
        endLine: 15,
        sourceFile: 'repo.dart',
      );

      final node = ParserAndValidator.parseAndValidate(block);
      expect(node.version, equals(1));
      expect(node.name, equals('DefaultAICoachRepository'));
      expect(node.type, equals('repository'));
      expect(node.dependsOn, equals(['SQLiteDatabase']));
      expect(node.owns, equals(['Cache']));
      expect(node.implements, equals(['AICoachRepository']));
      expect(node.invariants, equals(['must be thread safe']));
      expect(node.tags, equals(['db', 'offline']));
      expect(node.sourceFile, equals('repo.dart'));
    });

    test('should throw ValidationError on missing version', () {
      final block = ExtractedBlock(
        content: 'node: A\ntype: B',
        startLine: 1,
        endLine: 2,
        sourceFile: 'test.dart',
      );
      expect(() => ParserAndValidator.parseAndValidate(block), throwsA(isA<ValidationError>()));
    });

    test('should throw ValidationError on missing node', () {
      final block = ExtractedBlock(
        content: 'version: 1\ntype: B',
        startLine: 1,
        endLine: 2,
        sourceFile: 'test.dart',
      );
      expect(() => ParserAndValidator.parseAndValidate(block), throwsA(isA<ValidationError>()));
    });

    test('should throw ValidationError on missing type', () {
      final block = ExtractedBlock(
        content: 'version: 1\nnode: A',
        startLine: 1,
        endLine: 2,
        sourceFile: 'test.dart',
      );
      expect(() => ParserAndValidator.parseAndValidate(block), throwsA(isA<ValidationError>()));
    });

    test('should throw ValidationError on unrecognized field', () {
      final block = ExtractedBlock(
        content: 'version: 1\nnode: A\ntype: B\nextra_field: C',
        startLine: 1,
        endLine: 4,
        sourceFile: 'test.dart',
      );
      expect(() => ParserAndValidator.parseAndValidate(block), throwsA(isA<ValidationError>()));
    });
  });

  group('Graph Builder & Validator', () {
    test('should construct graph and detect duplicate node names', () {
      final node1 = RepoNode(version: 1, name: 'A', type: 'class', sourceFile: 'f1.dart');
      final node2 = RepoNode(version: 1, name: 'A', type: 'class', sourceFile: 'f2.dart');
      final errors = <ValidationError>[];

      final graph = GraphBuilder.build([node1, node2], errors);
      expect(graph.nodes.containsKey('A'), isTrue);
      expect(errors.length, equals(1));
      expect(errors.first.message, contains('Duplicate node name "A"'));
    });

    test('should detect circular ownership (direct cycle: A owns B, B owns A)', () {
      final nodeA = RepoNode(
        version: 1,
        name: 'A',
        type: 'class',
        owns: ['B'],
        sourceFile: 'a.dart',
      );
      final nodeB = RepoNode(
        version: 1,
        name: 'B',
        type: 'class',
        owns: ['A'],
        sourceFile: 'b.dart',
      );

      final errors = <ValidationError>[];
      final warnings = <ValidationWarning>[];
      final graph = GraphBuilder.build([nodeA, nodeB], errors);

      GraphValidator.validate(graph, errors, warnings);

      expect(errors.length, equals(1));
      expect(errors.first.message, contains('Circular ownership detected: A -> B -> A'));
    });

    test('should detect circular ownership (indirect cycle: A -> B -> C -> A)', () {
      final nodeA = RepoNode(version: 1, name: 'A', type: 'class', owns: ['B'], sourceFile: 'a.dart');
      final nodeB = RepoNode(version: 1, name: 'B', type: 'class', owns: ['C'], sourceFile: 'b.dart');
      final nodeC = RepoNode(version: 1, name: 'C', type: 'class', owns: ['A'], sourceFile: 'c.dart');

      final errors = <ValidationError>[];
      final warnings = <ValidationWarning>[];
      final graph = GraphBuilder.build([nodeA, nodeB, nodeC], errors);

      GraphValidator.validate(graph, errors, warnings);

      expect(errors.any((e) => e.message.contains('Circular ownership detected: A -> B -> C -> A')), isTrue);
    });

    test('should emit warnings for unresolved references', () {
      final nodeA = RepoNode(
        version: 1,
        name: 'A',
        type: 'class',
        dependsOn: ['B'],
        owns: ['C'],
        implements: ['D'],
        sourceFile: 'a.dart',
      );

      final errors = <ValidationError>[];
      final warnings = <ValidationWarning>[];
      final graph = GraphBuilder.build([nodeA], errors);

      GraphValidator.validate(graph, errors, warnings);

      expect(errors, isEmpty);
      expect(warnings.length, equals(3));
      expect(warnings.any((w) => w.message.contains('depends on "B"')), isTrue);
      expect(warnings.any((w) => w.message.contains('owns "C"')), isTrue);
      expect(warnings.any((w) => w.message.contains('implements "D"')), isTrue);
    });
  });

  group('QueryEngine', () {
    test('should query node and find dependents, owners, and implementers', () {
      final interfaceNode = RepoNode(version: 1, name: 'AIClient', type: 'interface', sourceFile: 'i.dart');
      final repoNode = RepoNode(
        version: 1,
        name: 'OpenRouterRepo',
        type: 'repository',
        implements: ['AIClient'],
        dependsOn: ['Dio'],
        sourceFile: 'r.dart',
      );
      final controllerNode = RepoNode(
        version: 1,
        name: 'ChatController',
        type: 'controller',
        owns: ['OpenRouterRepo'],
        dependsOn: ['AIClient'],
        sourceFile: 'c.dart',
      );

      final errors = <ValidationError>[];
      final graph = GraphBuilder.build([interfaceNode, repoNode, controllerNode], errors);
      final queryEngine = QueryEngine(graph);

      final interfaceQueryResult = queryEngine.queryNode('AIClient');
      expect(interfaceQueryResult, isNotNull);
      expect(interfaceQueryResult!.implementers, equals(['OpenRouterRepo']));
      expect(interfaceQueryResult.dependents, equals(['ChatController']));

      final repoNeighbors = queryEngine.getNeighbors('OpenRouterRepo');
      expect(repoNeighbors, isNotNull);
      expect(repoNeighbors!['implements'], equals(['AIClient']));
      expect(repoNeighbors['owners'], equals(['ChatController']));
    });
  });

  group('MermaidExporter', () {
    test('should export valid Mermaid diagram string', () {
      final interfaceNode = RepoNode(version: 1, name: 'AIClient', type: 'interface', sourceFile: 'i.dart');
      final repoNode = RepoNode(
        version: 1,
        name: 'OpenRouterRepo',
        type: 'repository',
        implements: ['AIClient'],
        sourceFile: 'r.dart',
      );

      final errors = <ValidationError>[];
      final graph = GraphBuilder.build([interfaceNode, repoNode], errors);

      final mermaid = MermaidExporter.export(graph);
      expect(mermaid, contains('graph TD'));
      expect(mermaid, contains('AIClient["AIClient ‹interface›"]'));
      expect(mermaid, contains('OpenRouterRepo[("OpenRouterRepo")]'));
      expect(mermaid, contains('OpenRouterRepo -.->|implements| AIClient'));
    });
  });

  group('AstVerifier', () {
    test('should pass when node declaration matches source code declaration', () {
      final node = RepoNode(version: 1, name: 'MyService', type: 'service', sourceFile: 's.dart');
      final errors = <ValidationError>[];
      AstVerifier.verifyNodeDeclaration(node, 'abstract class MyService {}', errors);
      expect(errors, isEmpty);
    });

    test('should fail when node declaration is a phantom name not in code', () {
      final node = RepoNode(version: 1, name: 'PhantomClass', type: 'class', sourceFile: 's.dart');
      final errors = <ValidationError>[];
      AstVerifier.verifyNodeDeclaration(node, 'class RealClass {}', errors);
      expect(errors.length, equals(1));
      expect(errors.first.message, contains('does not correspond to a valid declaration'));
    });
  });

  group('ImpactAnalyzer', () {
    test('should calculate direct and indirect blast radius correctly', () {
      final baseInterface = RepoNode(version: 1, name: 'BaseService', type: 'interface', sourceFile: 'b.dart');
      final implRepo = RepoNode(
        version: 1,
        name: 'ImplRepo',
        type: 'repository',
        implements: ['BaseService'],
        sourceFile: 'i.dart',
      );
      final controller = RepoNode(
        version: 1,
        name: 'AppController',
        type: 'controller',
        owns: ['ImplRepo'],
        sourceFile: 'c.dart',
      );

      final errors = <ValidationError>[];
      final graph = GraphBuilder.build([baseInterface, implRepo, controller], errors);
      final analyzer = ImpactAnalyzer(graph);

      final impact = analyzer.analyzeImpact('BaseService');
      expect(impact, isNotNull);
      expect(impact!.directImpact, equals(['ImplRepo']));
      expect(impact.indirectImpact, equals(['AppController']));
      expect(impact.totalImpactedCount, equals(2));
    });
  });

  group('IncrementalCacheManager', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('repograph_cache_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test('should cache and retrieve blocks based on file modification timestamp', () {
      final file = File(p.join(tempDir.path, 'cached.dart'));
      file.writeAsStringSync('/// @repograph\n/// version: 1\n/// node: CachedNode\n/// type: class\n/// @end');

      final cacheManager = IncrementalCacheManager(tempDir.path);
      final extracted = MetadataExtractor.extract(file, 'cached.dart');
      cacheManager.updateCache(file, 'cached.dart', extracted);
      cacheManager.save();

      final newCacheManager = IncrementalCacheManager(tempDir.path);
      newCacheManager.load();
      final cachedBlocks = newCacheManager.getCachedBlocks(file, 'cached.dart');

      expect(cachedBlocks, isNotNull);
      expect(cachedBlocks!.length, equals(1));
      expect(cachedBlocks.first.content, contains('node: CachedNode'));
    });
  });
}
