import 'dart:io';
import 'package:path/path.dart' as p;

/// @repograph
/// version: 1
/// node: Scanner
/// type: class
/// depends_on:
///   - RepoNode
/// @end
class Scanner {
  /// Scans [dirPath] recursively for `.dart` files, ignoring hidden directories,
  /// `.git`, `.dart_tool`, and `build` directories.
  static List<File> scan(String dirPath) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      throw ArgumentError('Directory does not exist: $dirPath');
    }

    final files = <File>[];
    // We list sync, handling errors if any directory is unreadable
    try {
      final entities = dir.listSync(recursive: true, followLinks: false);
      for (final entity in entities) {
        if (entity is File && p.extension(entity.path) == '.dart') {
          final relative = p.relative(entity.path, from: dirPath);
          final parts = p.split(relative);
          
          // Ignore any file that lives inside a hidden directory, .git, .dart_tool, or build
          bool shouldIgnore = false;
          for (final part in parts) {
            if (part.startsWith('.') || part == 'build' || part == 'node_modules') {
              shouldIgnore = true;
              break;
            }
          }
          if (shouldIgnore) continue;

          files.add(entity);
        }
      }
    } catch (e) {
      // If we fail to list directory, propagate or throw
      rethrow;
    }
    return files;
  }
}
