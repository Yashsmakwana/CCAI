import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'models.dart';
import 'extractor.dart';

class CacheEntry {
  final int lastModified;
  final List<Map<String, dynamic>> blocksJson;

  CacheEntry({
    required this.lastModified,
    required this.blocksJson,
  });

  Map<String, dynamic> toJson() => {
        'last_modified': lastModified,
        'blocks': blocksJson,
      };

  factory CacheEntry.fromJson(Map<String, dynamic> json) {
    return CacheEntry(
      lastModified: json['last_modified'] as int,
      blocksJson: (json['blocks'] as List).cast<Map<String, dynamic>>(),
    );
  }
}

class IncrementalCacheManager {
  final String cacheFilePath;
  Map<String, CacheEntry> _cache = {};

  IncrementalCacheManager(String targetDir)
      : cacheFilePath = p.join(targetDir, '.repograph_cache.json');

  void load() {
    final file = File(cacheFilePath);
    if (!file.existsSync()) return;

    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      _cache = json.map(
        (key, value) => MapEntry(
          key,
          CacheEntry.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      _cache = {};
    }
  }

  void save() {
    final file = File(cacheFilePath);
    try {
      final json = _cache.map((key, value) => MapEntry(key, value.toJson()));
      file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(json));
    } catch (_) {}
  }

  List<ExtractedBlock>? getCachedBlocks(File file, String relativePath) {
    final stat = file.statSync();
    final lastMod = stat.modified.millisecondsSinceEpoch;
    final entry = _cache[relativePath];

    if (entry != null && entry.lastModified == lastMod) {
      return entry.blocksJson.map((b) {
        return ExtractedBlock(
          content: b['content'] as String,
          startLine: b['start_line'] as int,
          endLine: b['end_line'] as int,
          sourceFile: relativePath,
        );
      }).toList();
    }
    return null;
  }

  void updateCache(File file, String relativePath, List<ExtractedBlock> blocks) {
    final stat = file.statSync();
    final lastMod = stat.modified.millisecondsSinceEpoch;

    final blocksJson = blocks.map((b) => {
          'content': b.content,
          'start_line': b.startLine,
          'end_line': b.endLine,
        }).toList();

    _cache[relativePath] = CacheEntry(
      lastModified: lastMod,
      blocksJson: blocksJson,
    );
  }
}
