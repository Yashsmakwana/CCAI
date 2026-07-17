# Design Analysis: R1. Leet Speak Character Shifter Widget (LeetShifterText)

This document provides the implementation design for the `LeetShifterText` widget as requested for Milestone 1 in CareerCraft AI.

---

## 1. Code Structure for `LeetShifterText`

The stateful widget will be created in a new file at:  
`app/lib/features/career_path/presentation/leet_shifter_text.dart`

### Code Implementation

```dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// A widget that renders text with a dynamic leet-speak character shifting effect
/// and a blinking block cursor.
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
  late String _shiftedText;
  Timer? _shiftTimer;
  Timer? _cursorTimer;
  bool _showCursor = true;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _shiftedText = _applyLeetShift(widget.text);
    _startTimers();
  }

  @override
  void didUpdateWidget(LeetShifterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _shiftedText = _applyLeetShift(widget.text);
    }
  }

  @override
  void dispose() {
    _shiftTimer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    // 80ms interval for shifting characters
    _shiftTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (mounted) {
        setState(() {
          _shiftedText = _applyLeetShift(widget.text);
        });
      }
    });

    // 500ms interval for blinking block cursor
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          _showCursor = !_showCursor;
        });
      }
    });
  }

  String _applyLeetShift(String input) {
    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final char = input[i];
      final upperChar = char.toUpperCase();

      // Target characters (case-insensitively): A, E, I, O, S, T
      if (const {'A', 'E', 'I', 'O', 'S', 'T'}.contains(upperChar)) {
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
    // If no style is specified, fallback to DefaultTextStyle of the context
    final textStyle = widget.style ?? DefaultTextStyle.of(context).style;
    
    // Emerald green hex color: 0xFF10B981 (standard Emerald 500)
    final cursorStyle = textStyle.copyWith(
      color: _showCursor ? const Color(0xFF10B981) : Colors.transparent,
      fontStyle: FontStyle.normal, // Keep the block cursor upright
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: _shiftedText, style: textStyle),
          TextSpan(text: '_', style: cursorStyle),
        ],
      ),
    );
  }
}
```

---

## 2. Edits for `interview_screen.dart`

To integrate `LeetShifterText`, two edits are needed in `app/lib/features/career_path/presentation/interview_screen.dart`:

### Edit 1: Adding the Import
Near the top of the file (around line 5), import the new widget:

```dart
// Before:
import 'package:google_fonts/google_fonts.dart';
import 'interview_controller.dart';

// After:
import 'package:google_fonts/google_fonts.dart';
import 'interview_controller.dart';
import 'leet_shifter_text.dart';
```

### Edit 2: Replacing the thinking... Loading Text
In the loading section around lines 238–245:

```dart
// Before:
                    Text(
                      'thinking...',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgSubtle,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),

// After:
                    LeetShifterText(
                      text: 'thinking...',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgSubtle,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
```

---

## 3. Risks & Architectural Concerns

### 1. Timer Leaks and Widget Lifecycle
* **Risk**: Flutter timers can persist after a widget is removed from the widget tree, leading to memory leaks and `setState` exceptions on unmounted states.
* **Mitigation**: The design implements rigorous lifecycle management:
  * Timers are stored in local references `_shiftTimer` and `_cursorTimer`.
  * In the `dispose()` lifecycle method, both timers are canceled via `cancel()`.
  * The timer callbacks are wrapped with `if (mounted)` checks before invoking `setState`.

### 2. Rendering & Layout Jitter
* **Risk**: The block cursor `_` is dynamically blinking. If the cursor is removed from the widget tree when hidden (e.g. using `if (_showCursor) Text('_')`), the width of the loading text will fluctuate by the width of the `_` character, leading to annoying horizontal layout shifts (flickering of the trailing end).
* **Mitigation**: Rather than omitting the cursor character, we alternate its color between the emerald green accent `0xFF10B981` and `Colors.transparent`. This keeps the character layout bounds fixed and eliminates layout shifts.

### 3. Performance & Rebuild Scope Optimization
* **Risk**: Shifting character states every 80ms (12.5 FPS) could force the entire screen containing the chat view to rebuild, causing significant frame drops during scroll interactions.
* **Mitigation**: The design fully isolates the timer and mutable state (`_shiftedText` and `_showCursor`) inside the child `LeetShifterText` widget. When the timer triggers, `setState` only re-evaluates `LeetShifterText` and does not propagate to `InterviewScreen` or any other components, keeping performance overhead virtually zero.
