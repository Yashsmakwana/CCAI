import 'dart:io';
import 'models.dart';

class ExtractedBlock {
  final String content;
  final int startLine;
  final int endLine;
  final String sourceFile;

  ExtractedBlock({
    required this.content,
    required this.startLine,
    required this.endLine,
    required this.sourceFile,
  });
}

class MetadataExtractor {
  /// Extracts all `@repograph` blocks from the given [file].
  ///
  /// Strips the leading `/// ` comment prefix from each line, preserving
  /// indentation relative to the `/// ` prefix.
  static List<ExtractedBlock> extract(File file, String relativePath) {
    final blocks = <ExtractedBlock>[];
    final lines = file.readAsLinesSync();

    bool insideBlock = false;
    int startLine = 0;
    final blockLines = <String>[];

    // Match start: optional whitespace, then "///", optional whitespace, then "@repograph"
    final startRegExp = RegExp(r'^\s*///\s*@repograph\s*$');
    // Match end: optional whitespace, then "///", optional whitespace, then "@end"
    final endRegExp = RegExp(r'^\s*///\s*@end\s*$');
    // Match any comment line: optional whitespace, "///", then optional single space
    final commentLineRegExp = RegExp(r'^\s*/// ?(.*)$');

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lineNum = i + 1;

      if (!insideBlock) {
        if (startRegExp.hasMatch(line)) {
          insideBlock = true;
          startLine = lineNum;
          blockLines.clear();
        }
      } else {
        if (endRegExp.hasMatch(line)) {
          insideBlock = false;
          final content = blockLines.join('\n');
          blocks.add(ExtractedBlock(
            content: content,
            startLine: startLine,
            endLine: lineNum,
            sourceFile: relativePath,
          ));
        } else {
          final match = commentLineRegExp.firstMatch(line);
          if (match != null) {
            // Strip the prefix and add the rest
            blockLines.add(match.group(1) ?? '');
          } else {
            // Line doesn't start with "///", which is invalid inside a block
            throw ValidationError(
              'Invalid content inside @repograph block at line $lineNum: every line in the block must be a "///" comment.',
              relativePath,
            );
          }
        }
      }
    }

    if (insideBlock) {
      throw ValidationError(
        'Unterminated @repograph block starting at line $startLine.',
        relativePath,
      );
    }

    return blocks;
  }
}
