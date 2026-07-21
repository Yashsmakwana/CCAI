import 'package:yaml/yaml.dart';
import 'models.dart';
import 'extractor.dart';

class ParserAndValidator {
  static const Set<String> _allowedKeys = {
    'version',
    'node',
    'type',
    'depends_on',
    'owns',
    'implements',
    'invariants',
    'tags',
  };

  /// Parses and validates an [ExtractedBlock], returning a [RepoNode].
  ///
  /// Throws a [ValidationError] if schema validation fails or YAML is malformed.
  static RepoNode parseAndValidate(ExtractedBlock block) {
    dynamic yaml;
    try {
      yaml = loadYaml(block.content);
    } catch (e) {
      throw ValidationError(
        'YAML parsing failed: $e\nContent:\n${block.content}',
        block.sourceFile,
      );
    }

    if (yaml == null) {
      throw ValidationError('Empty metadata block.', block.sourceFile);
    }

    if (yaml is! Map) {
      throw ValidationError(
        'Metadata block must be a YAML map (got ${yaml.runtimeType}).',
        block.sourceFile,
      );
    }

    // Check for unrecognized fields
    for (final key in yaml.keys) {
      if (key is! String || !_allowedKeys.contains(key)) {
        throw ValidationError(
          'Unrecognized field "$key" in metadata block. Allowed fields: ${_allowedKeys.join(", ")}.',
          block.sourceFile,
        );
      }
    }

    // 1. Validate version (mandatory int)
    final versionVal = yaml['version'];
    if (versionVal == null) {
      throw ValidationError('Missing mandatory field "version".', block.sourceFile);
    }
    if (versionVal is! int) {
      throw ValidationError('Field "version" must be an integer (got: $versionVal).', block.sourceFile);
    }

    // 2. Validate node (mandatory string)
    final nodeVal = yaml['node'];
    if (nodeVal == null) {
      throw ValidationError('Missing mandatory field "node".', block.sourceFile);
    }
    if (nodeVal is! String || nodeVal.trim().isEmpty) {
      throw ValidationError('Field "node" must be a non-empty string.', block.sourceFile);
    }

    // 3. Validate type (mandatory string)
    final typeVal = yaml['type'];
    if (typeVal == null) {
      throw ValidationError('Missing mandatory field "type".', block.sourceFile);
    }
    if (typeVal is! String || typeVal.trim().isEmpty) {
      throw ValidationError('Field "type" must be a non-empty string.', block.sourceFile);
    }

    // 4. Validate optional lists
    final dependsOn = _validateStringList(yaml['depends_on'], 'depends_on', block.sourceFile);
    final owns = _validateStringList(yaml['owns'], 'owns', block.sourceFile);
    final implements = _validateStringList(yaml['implements'], 'implements', block.sourceFile);
    final invariants = _validateStringList(yaml['invariants'], 'invariants', block.sourceFile);
    final tags = _validateStringList(yaml['tags'], 'tags', block.sourceFile);

    return RepoNode(
      version: versionVal,
      name: nodeVal,
      type: typeVal,
      dependsOn: dependsOn,
      owns: owns,
      implements: implements,
      invariants: invariants,
      tags: tags,
      sourceFile: block.sourceFile,
    );
  }

  static List<String> _validateStringList(dynamic value, String fieldName, String sourceFile) {
    if (value == null) return const [];
    if (value is! List) {
      throw ValidationError('Field "$fieldName" must be a list.', sourceFile);
    }
    final result = <String>[];
    for (int i = 0; i < value.length; i++) {
      final item = value[i];
      if (item is! String) {
        throw ValidationError('Item at index $i in "$fieldName" must be a string (got: $item).', sourceFile);
      }
      result.add(item);
    }
    return result;
  }
}
