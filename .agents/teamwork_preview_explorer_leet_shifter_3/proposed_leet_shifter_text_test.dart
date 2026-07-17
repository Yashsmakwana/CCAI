import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// Note: Relative import or package import can be used based on test location
// e.g. import 'package:careercraft/features/career_path/presentation/leet_shifter_text.dart';

import 'package:careercraft/features/career_path/presentation/leet_shifter_text.dart';

void main() {
  testWidgets('LeetShifterText renders initial text and cursor', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeetShifterText(text: 'testing'),
        ),
      ),
    );

    // Verify widget exists
    expect(find.byType(LeetShifterText), findsOneWidget);

    // Rich text should contain the cursor '_'
    expect(find.textContaining('_'), findsOneWidget);
  });

  testWidgets('LeetShifterText periodic timers update state without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeetShifterText(text: 'AEIOST'),
        ),
      ),
    );

    // Advance time by 80ms to trigger shifting timer
    await tester.pump(const Duration(milliseconds: 80));

    // Advance time by 420ms (total 500ms) to trigger blink timer
    await tester.pump(const Duration(milliseconds: 420));

    // Ensure it compiles and ticks without issues
    expect(find.byType(LeetShifterText), findsOneWidget);
  });
}
