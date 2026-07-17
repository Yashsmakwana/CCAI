import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// A stateful widget that displays a text with a "character decryption" look.
/// It shifts target characters (A, E, I, O, S, T case-insensitively) to their
/// Leet-speak analogs with a 30% probability on an 80ms timer interval.
/// It also appends an emerald green blinking block cursor `_` at the end of the text.
class LeetShifterText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const LeetShifterText({
    super.key,
    required this.text,
    this.style,
  });

  @override
  State<LeetShifterText> createState() => _LeetShifterTextState();
}

class _LeetShifterTextState extends State<LeetShifterText> {
  late Timer _shifterTimer;
  late Timer _blinkTimer;
  late String _displayedText;
  bool _showCursor = true;
  final Random _random = Random();

  // Leet mapping
  static const Map<String, List<String>> _leetMap = {
    'a': ['4'],
    'e': ['3'],
    'i': ['1', '|'],
    'o': ['0'],
    's': ['5', '\$'],
    't': ['7', '+'],
  };

  @override
  void initState() {
    super.initState();
    _displayedText = _shiftText(widget.text);

    // 80ms interval for shifting characters
    _shifterTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (mounted) {
        setState(() {
          _displayedText = _shiftText(widget.text);
        });
      }
    });

    // 500ms interval for blinking block cursor
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          _showCursor = !_showCursor;
        });
      }
    });
  }

  @override
  void didUpdateWidget(LeetShifterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _displayedText = _shiftText(widget.text);
    }
  }

  @override
  void dispose() {
    _shifterTimer.cancel();
    _blinkTimer.cancel();
    super.dispose();
  }

  String _shiftText(String input) {
    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final char = input[i];
      final lowerChar = char.toLowerCase();
      if (_leetMap.containsKey(lowerChar)) {
        if (_random.nextDouble() < 0.3) {
          final options = _leetMap[lowerChar]!;
          final replacement = options[_random.nextInt(options.length)];
          buffer.write(replacement);
        } else {
          buffer.write(char);
        }
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ?? GoogleFonts.jetBrainsMono(
      fontSize: 12,
      fontStyle: FontStyle.italic,
    );

    // Using Text.rich to inherit ambient DefaultTextStyle styling properly.
    return Text.rich(
      TextSpan(
        style: textStyle,
        children: [
          TextSpan(text: _displayedText),
          TextSpan(
            text: '_',
            style: textStyle.copyWith(
              // Emerald green cursor (hex: 0xFF10B981)
              // We toggle color to transparent to avoid layout shifting (width changes)
              color: _showCursor ? const Color(0xFF10B981) : Colors.transparent,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal, // Keep the block cursor upright
            ),
          ),
        ],
      ),
    );
  }
}
