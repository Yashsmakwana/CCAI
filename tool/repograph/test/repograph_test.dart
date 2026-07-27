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
      final nodeA = RepoNode(version: 1, name: 'A', type: 'class', owns: ['B'], sourceFile: 'a.dart');
      final nodeB = RepoNode(version: 1, name: 'B', type: 'class', owns: ['A'], sourceFile: 'b.dart');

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

  group('DependencyAnalyzer', () {
    test('should compute counts, transitive closure, depth, and cycles', () {
      final nodeA = RepoNode(version: 1, name: 'A', type: 'service', dependsOn: ['B'], sourceFile: 'a.dart');
      final nodeB = RepoNode(version: 1, name: 'B', type: 'repository', dependsOn: ['C'], sourceFile: 'b.dart');
      final nodeC = RepoNode(version: 1, name: 'C', type: 'database', dependsOn: ['A'], sourceFile: 'c.dart');
      final nodeD = RepoNode(version: 1, name: 'D', type: 'helper', dependsOn: ['C'], sourceFile: 'd.dart');

      final graph = GraphBuilder.build([nodeA, nodeB, nodeC, nodeD], []);
      final analyzer = DependencyAnalyzer(graph);
      final result = analyzer.analyze();

      expect(result.totalDependencies, equals(4));
      expect(result.cycles.length, equals(1));
      expect(result.cycles.first, unorderedEquals(['A', 'B', 'C']));

      final statsD = result.nodeStats['D'];
      expect(statsD, isNotNull);
      expect(statsD!.outgoingCount, equals(1));
      expect(statsD.transitiveClosure, containsAll(['C', 'A', 'B']));

      final json = result.toJson();
      expect(json['total_dependencies'], equals(4));
      expect(json['strongly_connected_components'], isNotNull);
    });
  });

  group('OwnershipAnalyzer', () {
    test('should report orphan nodes, duplicated ownership, cycles, and hierarchy trees', () {
      final rootController = RepoNode(version: 1, name: 'RootController', type: 'controller', owns: ['ChildService'], sourceFile: 'rc.dart');
      final childService = RepoNode(version: 1, name: 'ChildService', type: 'service', owns: ['SharedSubComponent'], sourceFile: 'cs.dart');
      final anotherController = RepoNode(version: 1, name: 'AnotherController', type: 'controller', owns: ['SharedSubComponent'], sourceFile: 'ac.dart');
      final orphan = RepoNode(version: 1, name: 'OrphanComponent', type: 'utility', sourceFile: 'o.dart');

      final graph = GraphBuilder.build([rootController, childService, anotherController, orphan], []);
      final analyzer = OwnershipAnalyzer(graph);
      final result = analyzer.analyze();

      expect(result.orphanNodes, equals(['OrphanComponent']));
      expect(result.duplicatedOwnership.containsKey('SharedSubComponent'), isTrue);
      expect(result.duplicatedOwnership['SharedSubComponent'], unorderedEquals(['ChildService', 'AnotherController']));

      expect(result.hierarchyTrees.length, equals(2));
      final rootTree = result.hierarchyTrees.firstWhere((t) => t.name == 'RootController');
      expect(rootTree.children.first.name, equals('ChildService'));

      final json = result.toJson();
      expect(json['orphan_nodes'], equals(['OrphanComponent']));
      expect(json['total_root_owners'], equals(2));
    });

    test('should detect ownership cycles', () {
      final compA = RepoNode(version: 1, name: 'CompA', type: 'component', owns: ['CompB'], sourceFile: 'a.dart');
      final compB = RepoNode(version: 1, name: 'CompB', type: 'component', owns: ['CompA'], sourceFile: 'b.dart');

      final graph = GraphBuilder.build([compA, compB], []);
      final analyzer = OwnershipAnalyzer(graph);
      final result = analyzer.analyze();

      expect(result.ownershipCycles.length, equals(1));
      expect(result.ownershipCycles.first, equals(['CompA', 'CompB', 'CompA']));
    });
  });

  group('LayerAnalyzer', () {
    test('should infer layers and detect directional layer violations', () {
      final page = RepoNode(version: 1, name: 'LoginPage', type: 'page', dependsOn: ['LoginController'], sourceFile: 'p.dart');
      final controller = RepoNode(version: 1, name: 'LoginController', type: 'controller', dependsOn: ['AuthUseCase'], sourceFile: 'c.dart');
      final useCase = RepoNode(version: 1, name: 'AuthUseCase', type: 'usecase', dependsOn: ['UserEntity'], sourceFile: 'u.dart');
      final entity = RepoNode(version: 1, name: 'UserEntity', type: 'entity', dependsOn: ['LoginPage'], sourceFile: 'e.dart'); // Invalid: domain depends on presentation!

      final graph = GraphBuilder.build([page, controller, useCase, entity], []);
      final analyzer = LayerAnalyzer(graph);
      final result = analyzer.analyze();

      expect(result.nodeLayers['LoginPage'], equals('presentation'));
      expect(result.nodeLayers['LoginController'], equals('presentation'));
      expect(result.nodeLayers['AuthUseCase'], equals('application'));
      expect(result.nodeLayers['UserEntity'], equals('domain'));

      expect(result.violations.length, equals(1));
      expect(result.violations.first.fromNode, equals('UserEntity'));
      expect(result.violations.first.toNode, equals('LoginPage'));
      expect(result.violations.first.ruleViolated, equals('Domain Isolation'));

      final json = result.toJson();
      expect(json['layer_distribution']['domain'], equals(1));
      expect(json['violations'], isNotEmpty);
    });
  });

  group('InvariantAnalyzer', () {
    test('should evaluate declared and built-in architectural invariants', () {
      final repo = RepoNode(
        version: 1,
        name: 'UserRepository',
        type: 'repository',
        dependsOn: ['UserView'],
        invariants: ['repository never depends on UI'],
        sourceFile: 'r.dart',
      );
      final view = RepoNode(version: 1, name: 'UserView', type: 'view', sourceFile: 'v.dart');

      final graph = GraphBuilder.build([repo, view], []);
      final analyzer = InvariantAnalyzer(graph);
      final result = analyzer.analyze();

      expect(result.status, equals('failed'));
      expect(result.violations, isNotEmpty);
      expect(result.violations.any((v) => v.nodeName == 'UserRepository' && v.ruleName.contains('No UI Dependency Invariant')), isTrue);

      final json = result.toJson();
      expect(json['status'], equals('failed'));
      expect(json['violations_count'], equals(result.violations.length));
    });
  });

  group('HotspotAnalyzer', () {
    test('should identify bottlenecks, unstable dependencies, SPOFs, and hotspot scores', () {
      final hub = RepoNode(version: 1, name: 'CoreDatabase', type: 'database', dependsOn: ['ExternalApi'], sourceFile: 'db.dart');
      final extApi = RepoNode(version: 1, name: 'ExternalApi', type: 'api_client', sourceFile: 'api.dart');
      final app1 = RepoNode(version: 1, name: 'AppService1', type: 'service', dependsOn: ['CoreDatabase'], sourceFile: 's1.dart');
      final app2 = RepoNode(version: 1, name: 'AppService2', type: 'service', dependsOn: ['CoreDatabase'], sourceFile: 's2.dart');

      final graph = GraphBuilder.build([hub, extApi, app1, app2], []);
      final analyzer = HotspotAnalyzer(graph);
      final result = analyzer.analyze();

      expect(result.bottleneckNodes, contains('CoreDatabase'));
      expect(result.singlePointsOfFailure, contains('CoreDatabase'));

      final dbHotspot = result.hotspots.firstWhere((h) => h.nodeName == 'CoreDatabase');
      expect(dbHotspot.fanIn, equals(2));
      expect(dbHotspot.fanOut, equals(1));
      expect(dbHotspot.isBottleneck, isTrue);

      final json = result.toJson();
      expect(json['bottleneck_nodes'], contains('CoreDatabase'));
      expect(json['hotspots'], isNotEmpty);
    });
  });

  group('RepositoryHealthReport', () {
    test('should synthesize full health report and output all 8 sections in JSON', () {
      final repo = RepoNode(version: 1, name: 'UserRepo', type: 'repository', dependsOn: ['UserEntity'], sourceFile: 'r.dart');
      final entity = RepoNode(version: 1, name: 'UserEntity', type: 'entity', sourceFile: 'e.dart');

      final graph = GraphBuilder.build([repo, entity], []);
      final report = RepositoryHealthReport.generate(graph, [ValidationWarning('Unresolved reference')]);

      final json = report.toJson();
      expect(json.containsKey('architecture_summary'), isTrue);
      expect(json.containsKey('layer_distribution'), isTrue);
      expect(json.containsKey('ownership_statistics'), isTrue);
      expect(json.containsKey('dependency_statistics'), isTrue);
      expect(json.containsKey('hotspots'), isTrue);
      expect(json.containsKey('invariants'), isTrue);
      expect(json.containsKey('warnings'), isTrue);
      expect(json.containsKey('suggested_improvements'), isTrue);

      final archSummary = json['architecture_summary'];
      expect(archSummary['total_nodes'], equals(2));
      expect(archSummary['health_score'], isA<double>());
    });
  });
}
