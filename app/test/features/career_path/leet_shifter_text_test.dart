
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/career_path/presentation/leet_shifter_text.dart';

void main() {
  testWidgets('LeetShifterText initial rendering', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeetShifterText(text: 'AEIOST XYZ'),
        ),
      ),
    );

    // Verify it renders Text.rich
    final textFinder = find.byType(RichText);
    expect(textFinder, findsOneWidget);

    final richText = tester.widget<RichText>(textFinder);
    final textSpan = richText.text as TextSpan;
    
    // The top-level TextSpan contains the user's root TextSpan as its first child.
    final innerSpan = textSpan.children![0] as TextSpan;
    expect(innerSpan.children?.length, 2);
    
    // First span is the shifted text
    final shiftedSpan = innerSpan.children![0] as TextSpan;
    final shiftedText = shiftedSpan.text!;
    
    // Non-target characters XYZ should remain XYZ
    expect(shiftedText.contains('XYZ'), isTrue);
    expect(shiftedText.length, 10); // 'AEIOST XYZ' is 10 chars
    
    // Cursor span is second span
    final cursorSpan = innerSpan.children![1] as TextSpan;
    expect(cursorSpan.text, '_');
    expect(cursorSpan.style?.color, const Color(0xFF10B981));
  });

  testWidgets('LeetShifterText cursor blinks', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeetShifterText(text: 'thinking...'),
        ),
      ),
    );

    // Initial state: cursor is visible (color = 0xFF10B981)
    var richText = tester.widget<RichText>(find.byType(RichText));
    var textSpan = richText.text as TextSpan;
    var innerSpan = textSpan.children![0] as TextSpan;
    var cursorSpan = innerSpan.children![1] as TextSpan;
    expect(cursorSpan.style?.color, const Color(0xFF10B981));

    // Advance time by 500ms
    await tester.pump(const Duration(milliseconds: 500));

    // Cursor should toggle to transparent
    richText = tester.widget<RichText>(find.byType(RichText));
    textSpan = richText.text as TextSpan;
    innerSpan = textSpan.children![0] as TextSpan;
    cursorSpan = innerSpan.children![1] as TextSpan;
    expect(cursorSpan.style?.color, Colors.transparent);

    // Advance time by another 500ms
    await tester.pump(const Duration(milliseconds: 500));

    // Cursor should toggle back to visible
    richText = tester.widget<RichText>(find.byType(RichText));
    textSpan = richText.text as TextSpan;
    innerSpan = textSpan.children![0] as TextSpan;
    cursorSpan = innerSpan.children![1] as TextSpan;
    expect(cursorSpan.style?.color, const Color(0xFF10B981));
  });

  testWidgets('LeetShifterText character shifts periodically', (WidgetTester tester) async {
    // We use a long string of target characters to ensure high likelihood of at least one shift
    const targetString = 'AAAAAAEEEEEEIIIIIIOOOOOOSSSSSSTTTTTT';
    
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeetShifterText(text: targetString),
        ),
      ),
    );

    // Pump multiple times over 80ms intervals
    bool seenShift = false;
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 80));
      final richText = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richText.text as TextSpan;
      final innerSpan = textSpan.children![0] as TextSpan;
      final shiftedText = (innerSpan.children![0] as TextSpan).text!;
      
      // If any target character has been shifted to a Leet analog
      if (shiftedText != targetString) {
        seenShift = true;
        
        // Ensure no invalid characters are introduced
        // (Only target chars, digits, '|', '$', '+')
        final validChars = RegExp(r'^[AEIOSTaeiost431|05$7+]+$');
        expect(validChars.hasMatch(shiftedText), isTrue);
        break;
      }
    }
    
    expect(seenShift, isTrue, reason: 'Expected to see at least one Leet shift over 20 iterations');
  });
}



