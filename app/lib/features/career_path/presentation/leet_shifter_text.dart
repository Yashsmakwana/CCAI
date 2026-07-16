import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// A stateful widget that displays a string with a dynamic character decryption look.
/// It periodically shifts target characters (A, E, I, O, S, T case-insensitively)
/// to their Leet-speak analogs with a 30% probability on an 80ms interval.
///
/// It also appends an emerald green blinking block cursor `_` at the end of the text,
/// blinking every 500ms.
class LeetShifterText extends StatefulWidget {
  /// The base text to be displayed and shifted.
  final String text;

  /// The text style of the main text.
  final TextStyle? style;

  /// The color of the blinking block cursor.
  final Color cursorColor;

  const LeetShifterText({
    super.key,
    this.text = 'thinking...',
    this.style,
    this.cursorColor = const Color(0xFF10B981), // Emerald green
  });

  @override
  State<LeetShifterText> createState() => _LeetShifterTextState();
}

class _LeetShifterTextState extends State<LeetShifterText> {
  late String _shiftedText;
  bool _showCursor = true;
  Timer? _shiftTimer;
  Timer? _cursorTimer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // Initialize immediately so the first frame is already encrypted
    _shiftedText = _generateShiftedText();
    _startTimers();
  }

  @override
  void didUpdateWidget(LeetShifterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the parent updates the text dynamically, regenerate immediately
    if (oldWidget.text != widget.text) {
      _shiftedText = _generateShiftedText();
    }
  }

  @override
  void dispose() {
    // Cancel timers to prevent memory leaks and setState-after-dispose exceptions
    _shiftTimer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  /// Start the periodic timers for character shifting (80ms) and cursor blinking (500ms).
  void _startTimers() {
    _shiftTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (mounted) {
        setState(() {
          _shiftedText = _generateShiftedText();
        });
      }
    });

    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          _showCursor = !_showCursor;
        });
      }
    });
  }

  /// Iterates through the characters of [widget.text] and shifts target characters
  /// (A, E, I, O, S, T case-insensitively) to their Leet-speak equivalents with a 30% probability.
  String _generateShiftedText() {
    final buffer = StringBuffer();
    for (int i = 0; i < widget.text.length; i++) {
      final char = widget.text[i];
      final upperChar = char.toUpperCase();
      if (_isTargetChar(upperChar)) {
        if (_random.nextDouble() < 0.3) {
          buffer.write(_getLeetAnalog(upperChar));
        } else {
          buffer.write(char);
        }
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  /// Check if a character is a target for shifting.
  bool _isTargetChar(String char) {
    return char == 'A' || char == 'E' || char == 'I' || char == 'O' || char == 'S' || char == 'T';
  }

  /// Returns a random Leet-speak analog for the given target uppercase character.
  String _getLeetAnalog(String char) {
    switch (char) {
      case 'A':
        return '4';
      case 'E':
        return '3';
      case 'I':
        return _random.nextBool() ? '1' : '|';
      case 'O':
        return '0';
      case 'S':
        return _random.nextBool() ? '5' : '\$';
      case 'T':
        return _random.nextBool() ? '7' : '+';
      default:
        return char;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textStyle = widget.style ?? DefaultTextStyle.of(context).style;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: _shiftedText,
            style: textStyle,
          ),
          TextSpan(
            text: '_',
            style: textStyle.copyWith(
              color: _showCursor ? widget.cursorColor : Colors.transparent,
              fontStyle: FontStyle.normal, // Keep the cursor upright even if main text is italicized
            ),
          ),
        ],
      ),
    );
  }
}
