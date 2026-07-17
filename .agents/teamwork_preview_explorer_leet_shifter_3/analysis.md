# Analysis & Design Report: LeetSpeak Character Shifter Widget (LeetShifterText)

## Executive Summary
This report presents the design and integration plan for `LeetShifterText`, a custom stateful loading widget designed for Milestone 1. It replaces the standard loading text in `InterviewScreen` with a dynamic, flickering decrypted look and a blinking cursor while maintaining high performance, zero layout jitter, and safe memory management.

---

## 1. Exact Code Structure for LeetShifterText

The widget will be placed in `app/lib/features/career_path/presentation/leet_shifter_text.dart`. 

### Proposed File Content (`proposed_leet_shifter_text.dart`)

```dart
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

  // Leet mapping per specification:
  // A -> 4, E -> 3, I -> 1/|, O -> 0, S -> 5/$, T -> 7/+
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

    // 80ms timer interval for dynamic character shifting
    _shifterTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (mounted) {
        setState(() {
          _displayedText = _shiftText(widget.text);
        });
      }
    });

    // 500ms timer interval for the block cursor blinking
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
    // If parent changes the base text, re-evaluate immediately to prevent lag.
    if (oldWidget.text != widget.text) {
      _displayedText = _shiftText(widget.text);
    }
  }

  @override
  void dispose() {
    // Crucial to cancel timers to avoid memory leaks
    _shifterTimer.cancel();
    _blinkTimer.cancel();
    super.dispose();
  }

  /// Evaluates each character of the string. If it matches a target character
  /// (case-insensitively), there is a 30% probability of replacing it with a
  /// random choice of its Leet analogs. Otherwise, the original character remains.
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
    // Fallback to default JetBrains Mono if no style is provided
    final textStyle = widget.style ?? GoogleFonts.jetBrainsMono(
      fontSize: 12,
      fontStyle: FontStyle.italic,
    );

    // Text.rich ensures the widget correctly inherits ambient styling (DefaultTextStyle)
    return Text.rich(
      TextSpan(
        style: textStyle,
        children: [
          TextSpan(text: _displayedText),
          TextSpan(
            text: '_',
            style: textStyle.copyWith(
              // Emerald green: Color(0xFF10B981)
              // Toggling opacity/transparency avoids horizontal layout jitter/width changes
              color: _showCursor ? const Color(0xFF10B981) : Colors.transparent,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.normal, // Keep block cursor upright even if text is italicized
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 2. Exact Edits for `interview_screen.dart`

To integrate the new widget, we make two modifications in `app/lib/features/career_path/presentation/interview_screen.dart`:

### 1. Import Section
Add a relative import to `leet_shifter_text.dart` near the existing imports:
```dart
import 'interview_controller.dart';
import 'leet_shifter_text.dart'; // Added relative import
```

### 2. Loading Indicator Replacement (Around Line 238)
Replace the static `Text` rendering of `thinking...` with `LeetShifterText`:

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

## 3. Risks & Concerns

1. **Rebuild Performance Scope (Mitigated)**:
   - *Risk*: A periodic 80ms timer triggers state updates frequently. If placed at a high level, it could cause the entire chat tree to repaint.
   - *Mitigation*: Since `setState` is called inside `_LeetShifterTextState`, Flutter's rebuild scope is strictly localized to the `LeetShifterText` widget subtree. The rest of `InterviewScreen` remains unpainted during these ticks.
2. **Memory Leaks and Timer Lifetime (Mitigated)**:
   - *Risk*: If the user navigates away or `state.isLoading` becomes false, the widget is unmounted. Un-disposed active timers would leak memory.
   - *Mitigation*: Both timers are explicitly cancelled inside the widget's lifecycle `dispose` method. Additionally, callbacks check `if (mounted)` before calling `setState`.
3. **Horizontal Layout Jitter (Mitigated)**:
   - *Risk*: Toggling the trailing cursor `_` in/out of the string (`text + '_'`) changes the width of the Text block, causing container borders or trailing icons to slide/wobble back and forth every 500ms.
   - *Mitigation*: The `_` character is always present in the widget tree, but we toggle its color to `Colors.transparent` instead of removing it. This ensures its width remains stable.
4. **RichText Ambient Style Stripping (Mitigated)**:
   - *Risk*: `RichText` does not automatically inherit the surrounding theme's typography or `DefaultTextStyle`.
   - *Mitigation*: We use `Text.rich(TextSpan(...))` which uses parent/ambient styling as its fallback base.
5. **Cursor Style Harmony (Mitigated)**:
   - *Risk*: The loading text has `fontStyle: FontStyle.italic`. If the cursor inherits this, the cursor block `_` will slant, which can look unintended.
   - *Mitigation*: The cursor block is explicitly styled with `fontStyle: FontStyle.normal` to keep it upright.
