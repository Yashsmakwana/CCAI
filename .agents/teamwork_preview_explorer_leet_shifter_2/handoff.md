# Handoff Report - LeetSpeak Character Shifter Widget Design

This report outlines the observations, logic chain, and implementation design for R1. Leet Speak Character Shifter Widget (LeetShifterText) for Milestone 1.

---

## 1. Observation

* **Target File and Location**: The "thinking..." loading text is rendered inside `app/lib/features/career_path/presentation/interview_screen.dart` around lines 224 to 248. Specifically:
  ```dart
  238:                     Text(
  239:                       'thinking...',
  240:                       style: GoogleFonts.jetBrainsMono(
  241:                         color: fgSubtle,
  242:                         fontSize: 12,
  243:                         fontStyle: FontStyle.italic,
  244:                       ),
  245:                     ),
  ```
* **Project Dependencies**: In `app/pubspec.yaml`, the project depends on Flutter SDK, Google Fonts, and Riverpod.
* **Environment Execution Restrictions**: The environment sandbox restricts running system terminal commands, returning:
  `C=\opening C:\ for ACL write: Access is denied.`

---

## 2. Logic Chain

1. **State Isolation**: A periodic timer running at 80ms (approx. 12.5 ticks/second) to shift character glyphs is high-frequency. If implemented in the main `InterviewScreen`, calling `setState` at this frequency would rebuild the entire screen and chat UI, causing severe frame drops during scroll interactions. Hence, we encapsulate this behavior within `LeetShifterText` as a self-contained `StatefulWidget`.
2. **Character Shifting**:
   * For target characters (A, E, I, O, S, T case-insensitively), a 30% probability check decides whether they shift.
   * On shift, they resolve to Leet-speak analogs (`A->4`, `E->3`, `I->1 or |`, `O->0`, `S->5 or $`, `T->7 or +`).
   * On non-target characters or a missed probability roll, the original letter/character is preserved.
3. **Cursor Jitter Avoidance**: Adding and removing a trailing `_` character causes the widget's layout width to expand and contract periodically. This triggers horizontal shifting in nearby UI elements. To mitigate this, we keep the character `_` permanently in the `TextSpan` and toggle its text color between the green accent (`Color(0xFF10B981)`) and `Colors.transparent`.
4. **Lifecycle and Memory Safety**: Timers must be explicitly canceled on disposal of `LeetShifterText`. This is handled by implementing the `dispose()` method and calling `_shiftTimer?.cancel()` and `_cursorTimer?.cancel()`. All timer updates check `if (mounted)` before calling `setState`.

---

## 3. Caveats

* **Execution Limitation**: Due to sandbox permissions, tests could not be run locally. Verification of the implementation's runtime behavior must be conducted by the next agent (Implementer) once the code is written.
* **Text Styles**: The widget defaults to the context's `DefaultTextStyle` if no style parameter is passed, ensuring seamless fallback.

---

## 4. Conclusion

The implementation design is fully scoped, correct, and ready for deployment. The new `LeetShifterText` widget will be written to `app/lib/features/career_path/presentation/leet_shifter_text.dart`, and `interview_screen.dart` will be modified to import and render the new widget. Detailed plans, exact code changes, and concerns are documented in `analysis.md`.

---

## 5. Verification Method

Once implemented, the next agent can verify the changes by:
1. **Running Tests**: Executing `flutter test` in the `app` folder to verify no build-time or runtime regressions occur.
2. **Visual Inspection**:
   * Launching the application and checking the Interview Screen.
   * Ensuring that when `state.isLoading` is true, the text "thinking..." exhibits a flickering leet-speak character shifting effect (A, E, I, O, S, T letters changing to analogs).
   * Verifying that an emerald green (`0xFF10B981`) block cursor `_` is visible at the end of the text and blinks every 500ms without causing the text width to jitter.
   * Checking that the blinking stops and the timers are properly disposed when the loading state finishes.
