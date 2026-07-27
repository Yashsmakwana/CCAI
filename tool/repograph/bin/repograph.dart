import 'dart:convert';
import 'dart:io';
import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:repograph/repograph.dart';

void main(List<String> arguments) {
  final parser = ArgParser();

  // Common options
  void addCommonFlags(ArgParser p) {
    p.addOption(
      'dir',
      abbr: 'd',
      help: 'Directory to scan for Dart files.',
      mandatory: true,
    );
    p.addFlag(
      'cache',
      help: 'Enable incremental caching to speed up parsing.',
      defaultsTo: false,
    );
    p.addFlag(
      'verify-ast',
      help: 'Verify that metadata nodes correspond to real source code declarations.',
      defaultsTo: true,
    );
  }

  // 1. validate command
  final validateCommand = ArgParser();
  addCommonFlags(validateCommand);

  // 2. analyze command
  final analyzeCommand = ArgParser();
  addCommonFlags(analyzeCommand);

  // 3. health command
  final healthCommand = ArgParser();
  addCommonFlags(healthCommand);

  // 4. impact command
  final impactCommand = ArgParser()
    ..addOption(
      'node',
      abbr: 'n',
      help: 'Name of the target node for blast radius / impact analysis.',
      mandatory: true,
    );
  addCommonFlags(impactCommand);

  // 5. dependencies command
  final dependenciesCommand = ArgParser()
    ..addOption(
      'node',
      abbr: 'n',
      help: 'Optional name of a specific node to inspect dependencies for.',
      mandatory: false,
    );
  addCommonFlags(dependenciesCommand);

  // 6. query command
  final queryCommand = ArgParser()
    ..addOption(
      'node',
      abbr: 'n',
      help: 'Name of the node to query.',
      mandatory: true,
    );
  addCommonFlags(queryCommand);

  // 7. neighbors command
  final neighborsCommand = ArgParser()
    ..addOption(
      'node',
      abbr: 'n',
      help: 'Name of the node to get neighbors for.',
      mandatory: true,
    );
  addCommonFlags(neighborsCommand);

  // 8. export command
  final exportCommand = ArgParser()
    ..addOption(
      'format',
      abbr: 'f',
      help: 'Export format: json or mermaid',
      defaultsTo: 'json',
      allowed: ['json', 'mermaid'],
    );
  addCommonFlags(exportCommand);

  parser.addCommand('validate', validateCommand);
  parser.addCommand('analyze', analyzeCommand);
  parser.addCommand('health', healthCommand);
  parser.addCommand('impact', impactCommand);
  parser.addCommand('dependencies', dependenciesCommand);
  parser.addCommand('query', queryCommand);
  parser.addCommand('neighbors', neighborsCommand);
  parser.addCommand('export', exportCommand);

  ArgResults results;
  try {
    results = parser.parse(arguments);
  } catch (e) {
    stderr.writeln('Error parsing arguments: $e');
    _printUsage(parser);
    exit(1);
  }

  final commandName = results.command?.name;
  if (commandName == null) {
    stderr.writeln('Error: Missing subcommand.');
    _printUsage(parser);
    exit(1);
  }

  final commandArgs = results.command!;
  final dirPath = commandArgs['dir'] as String;
  final useCache = commandArgs['cache'] as bool;
  final verifyAst = commandArgs['verify-ast'] as bool;

  final absoluteDir = Directory(dirPath).absolute;
  if (!absoluteDir.existsSync()) {
    stderr.writeln('Error: Directory "$dirPath" does not exist.');
    exit(1);
  }

  // Execute Pipeline with Cache and AST Verification
  final errors = <ValidationError>[];
  final warnings = <ValidationWarning>[];

  final cacheManager = IncrementalCacheManager(absoluteDir.path);
  if (useCache) {
    cacheManager.load();
  }

  final dartFiles = Scanner.scan(absoluteDir.path);
  final extractedBlocks = <ExtractedBlock>[];

  for (final file in dartFiles) {
    final relativePath = p.relative(file.path, from: absoluteDir.path);
    List<ExtractedBlock>? blocks;

    if (useCache) {
      blocks = cacheManager.getCachedBlocks(file, relativePath);
    }

    if (blocks == null) {
      try {
        blocks = MetadataExtractor.extract(file, relativePath);
        if (useCache) {
          cacheManager.updateCache(file, relativePath, blocks);
        }
      } on ValidationError catch (e) {
        errors.add(e);
        continue;
      } catch (e) {
        errors.add(ValidationError('Failed to extract metadata: $e', relativePath));
        continue;
      }
    }

    extractedBlocks.addAll(blocks);
  }

  if (useCache) {
    cacheManager.save();
  }

  final nodes = <RepoNode>[];
  for (final block in extractedBlocks) {
    try {
      final node = ParserAndValidator.parseAndValidate(block);
      nodes.add(node);

      if (verifyAst) {
        final fullPath = p.join(absoluteDir.path, block.sourceFile);
        final fileContent = File(fullPath).readAsStringSync();
        AstVerifier.verifyNodeDeclaration(node, fileContent, errors);
      }
    } on ValidationError catch (e) {
      errors.add(e);
    }
  }

  final graph = GraphBuilder.build(nodes, errors);
  GraphValidator.validate(graph, errors, warnings);

  // Print warnings (to stderr)
  for (final warning in warnings) {
    stderr.writeln(warning.toString());
  }

  // Print errors (to stderr) and exit if any
  if (errors.isNotEmpty) {
    for (final error in errors) {
      stderr.writeln(error.toString());
    }
    stderr.writeln('\nValidation failed with ${errors.length} error(s).');
    exit(1);
  }

  final queryEngine = QueryEngine(graph);
  final impactAnalyzer = ImpactAnalyzer(graph);

  final encoder = JsonEncoder.withIndent('  ');

  switch (commandName) {
    case 'validate':
      print(encoder.convert(graph.toJson()));
      break;

    case 'analyze':
      final depAnalysis = DependencyAnalyzer(graph).analyze().toJson();
      final ownAnalysis = OwnershipAnalyzer(graph).analyze().toJson();
      final layerAnalysis = LayerAnalyzer(graph).analyze().toJson();
      final invAnalysis = InvariantAnalyzer(graph).analyze().toJson();
      final hotspotAnalysis = HotspotAnalyzer(graph).analyze().toJson();

      final fullSuite = {
        'dependency_analysis': depAnalysis,
        'ownership_analysis': ownAnalysis,
        'layer_analysis': layerAnalysis,
        'invariant_analysis': invAnalysis,
        'hotspot_analysis': hotspotAnalysis,
      };

      print(encoder.convert(fullSuite));
      break;

    case 'health':
      final healthReport = RepositoryHealthReport.generate(graph, warnings);
      print(encoder.convert(healthReport.toJson()));
      break;

    case 'impact':
      final nodeName = commandArgs['node'] as String;
      final impactResult = impactAnalyzer.analyzeImpact(nodeName);
      if (impactResult == null) {
        stderr.writeln('Node "$nodeName" not found in repository graph.');
        exit(1);
      }
      print(encoder.convert(impactResult.toJson()));
      break;

    case 'dependencies':
      final nodeName = commandArgs['node'] as String?;
      final depAnalyzer = DependencyAnalyzer(graph);
      final depResult = depAnalyzer.analyze();

      if (nodeName != null && nodeName.isNotEmpty) {
        final nodeStat = depResult.nodeStats[nodeName];
        if (nodeStat == null) {
          stderr.writeln('Node "$nodeName" not found in repository graph.');
          exit(1);
        }
        print(encoder.convert(nodeStat.toJson()));
      } else {
        print(encoder.convert(depResult.toJson()));
      }
      break;

    case 'query':
      final nodeName = commandArgs['node'] as String;
      final queryResult = queryEngine.queryNode(nodeName);
      if (queryResult == null) {
        stderr.writeln('Node "$nodeName" not found in repository graph.');
        exit(1);
      }
      print(encoder.convert(queryResult.toJson()));
      break;

    case 'neighbors':
      final nodeName = commandArgs['node'] as String;
      final neighbors = queryEngine.getNeighbors(nodeName);
      if (neighbors == null) {
        stderr.writeln('Node "$nodeName" not found in repository graph.');
        exit(1);
      }
      print(encoder.convert(neighbors));
      break;

    case 'export':
      final format = commandArgs['format'] as String;
      if (format == 'mermaid') {
        print(MermaidExporter.export(graph));
      } else {
        print(encoder.convert(graph.toJson()));
      }
      break;

    default:
      stderr.writeln('Unknown command "$commandName".');
      _printUsage(parser);
      exit(1);
  }
}

void _printUsage(ArgParser parser) {
  print('Usage: dart repograph.dart <command> [options]');
  print('Commands: validate, analyze, health, impact, dependencies, query, neighbors, export');
  print(parser.usage);
}
