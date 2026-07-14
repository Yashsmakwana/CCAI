# UI Overhaul & Cyberpunk Onboarding Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement a sleek neo-minimalist visual overhaul for CCAI, complete with a step-by-step welcome onboarding flow and a cyberpunk leet-speak character decryption thinking animation.

**Architecture:** Use Feature-First Clean Architecture. The onboarding view handles input state collection, saves it via storage repositories, and updates the global router. A stateful character shifter animation executes text morph loops on the view layer.

**Tech Stack:** Flutter, Riverpod, GoRouter, Google Fonts (JetBrains Mono).

## Global Constraints
- **Package Name:** `careercraft` (must match `name: careercraft` in `pubspec.yaml`).
- **Typography:** `GoogleFonts.jetBrainsMono` used exclusively for all text elements.
- **Accents:** Emerald green (`#16a34a` / `#22c55e`) for loading states, cursors, and active borders.
- **Errors:** Log all failures; wrap all state assignments in `mounted` guards.

---

### Task 1: Leet Speak Character Shifter Widget

**Files:**
- Create: `app/lib/features/career_path/presentation/leet_shifter_text.dart`
- Test: `app/test/features/career_path/leet_shifter_text_test.dart`

**Interfaces:**
- Produces: `LeetShifterText(text: String, isAnimating: bool, style: TextStyle?)`

- [ ] **Step 1: Write the failing test**

Create `app/test/features/career_path/leet_shifter_text_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:careercraft/features/career_path/presentation/leet_shifter_text.dart';

void main() {
  testWidgets('LeetShifterText renders text and contains blinking caret', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LeetShifterText(
            text: 'CONNECTING',
            isAnimating: true,
          ),
        ),
      ),
    );

    expect(find.byType(LeetShifterText), findsOneWidget);
    // Caret character '_' should be present
    expect(find.textContaining('_'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/career_path/leet_shifter_text_test.dart`
Expected: FAIL due to missing `leet_shifter_text.dart` import/file.

- [ ] **Step 3: Write minimal implementation**

Create `app/lib/features/career_path/presentation/leet_shifter_text.dart`:
```dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LeetShifterText extends StatefulWidget {
  final String text;
  final bool isAnimating;
  final TextStyle? style;

  const LeetShifterText({
    super.key,
    required this.text,
    this.isAnimating = true,
    this.style,
  });

  @override
  State<LeetShifterText> createState() => _LeetShifterTextState();
}

class _LeetShifterTextState extends State<LeetShifterText> {
  Timer? _timer;
  late String _displayedText;
  bool _showCaret = true;
  Timer? _caretTimer;
  final _random = Random();

  final Map<String, String> _leetMap = {
    'A': '4',
    'E': '3',
    'I': '1',
    'O': '0',
    'S': '5',
    'T': '7',
    'a': '4',
    'e': '3',
    'i': '1',
    'o': '0',
    's': '5',
    't': '7',
  };

  @override
  void initState() {
    super.initState();
    _displayedText = widget.text;
    if (widget.isAnimating) {
      _startTimer();
    }
    _startCaretTimer();
  }

  @override
  void didUpdateWidget(covariant LeetShifterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _startTimer();
      } else {
        _timer?.cancel();
        setState(() {
          _displayedText = widget.text;
        });
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (!mounted) return;
      setState(() {
        _displayedText = _applyLeetShift(widget.text);
      });
    });
  }

  void _startCaretTimer() {
    _caretTimer?.cancel();
    _caretTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) return;
      setState(() {
        _showCaret = !_showCaret;
      });
    });
  }

  String _applyLeetShift(String input) {
    final buffer = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final char = input[i];
      if (_leetMap.containsKey(char) && _random.nextDouble() < 0.3) {
        buffer.write(_leetMap[char]);
      } else {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _caretTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.brightness == Brightness.dark
        ? const Color(0xFF22C55E)
        : const Color(0xFF16A34A);

    final defaultStyle = GoogleFonts.jetBrainsMono(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: theme.colorScheme.onBackground,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _displayedText,
          style: widget.style ?? defaultStyle,
        ),
        Opacity(
          opacity: _showCaret ? 1.0 : 0.0,
          child: Text(
            '_',
            style: (widget.style ?? defaultStyle).copyWith(color: accent),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/career_path/leet_shifter_text_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add test/features/career_path/leet_shifter_text_test.dart app/lib/features/career_path/presentation/leet_shifter_text.dart
git commit -m "feat: add LeetShifterText custom cyberpunk indicator widget"
```

---

### Task 2: Integrate LeetShifterText into Chat Screen Loading

**Files:**
- Modify: `app/lib/features/career_path/presentation/interview_screen.dart`

**Interfaces:**
- Consumes: `LeetShifterText`

- [ ] **Step 1: Edit the file to replace typing indicators**

Modify `app/lib/features/career_path/presentation/interview_screen.dart` lines 218–254 (where state.isLoading is handled):
```dart
<<<<
            // Loading / Typing Indicator
            if (state.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Text(
                      'AI',
                      style: GoogleFonts.jetBrainsMono(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'thinking...',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgSubtle,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
====
            // Loading / Typing Indicator
            if (state.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Text(
                      'AI',
                      style: GoogleFonts.jetBrainsMono(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    LeetShifterText(
                      text: 'SYNTHESIZING DATA',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgSubtle,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
>>>>
```
Also add import:
`import 'leet_shifter_text.dart';` at the top of the file.

- [ ] **Step 2: Run the test suite to ensure no compile breakage**

Run: `flutter test`
Expected: PASS

- [ ] **Step 3: Commit changes**

```bash
git add app/lib/features/career_path/presentation/interview_screen.dart
git commit -m "feat: integrate LeetShifterText cyberpunk decrypter loader inside InterviewScreen"
```

---

### Task 3: Welcome Onboarding Screen & Typewriter Transition

**Files:**
- Create: `app/lib/features/career_path/presentation/onboarding_screen.dart`
- Test: `app/test/features/career_path/onboarding_screen_test.dart`

**Interfaces:**
- Produces: `OnboardingScreen()`

- [ ] **Step 1: Write the onboarding test**

Create `app/test/features/career_path/onboarding_screen_test.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/features/career_path/presentation/onboarding_screen.dart';

void main() {
  testWidgets('OnboardingScreen renders initial splash text', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: OnboardingScreen(),
        ),
      ),
    );

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests to verify failure**

Run: `flutter test test/features/career_path/onboarding_screen_test.dart`
Expected: FAIL

- [ ] **Step 3: Write OnboardingScreen Implementation**

Create `app/lib/features/career_path/presentation/onboarding_screen.dart`:
```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../settings/presentation/ai_settings_controller.dart';
import '../../../core/ai/domain/ai_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0; // 0: splash, 1: provider, 2: model, 3: apikey, 4: outro
  String _introText = '';
  final String _targetIntro1 = 'Welcome to CCAI';
  final String _targetIntro2 = "Let's get you started";
  
  final _apiKeyController = TextEditingController();
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _startIntroAnimation();
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _startIntroAnimation() async {
    // Type line 1
    for (int i = 0; i <= _targetIntro1.length; i++) {
      if (!mounted) return;
      setState(() {
        _introText = _targetIntro1.substring(0, i);
      });
      await Future.delayed(const Duration(milliseconds: 60));
    }
    await Future.delayed(const Duration(milliseconds: 900));

    // Erase line 1
    for (int i = _targetIntro1.length; i >= 0; i--) {
      if (!mounted) return;
      setState(() {
        _introText = _targetIntro1.substring(0, i);
      });
      await Future.delayed(const Duration(milliseconds: 30));
    }
    await Future.delayed(const Duration(milliseconds: 300));

    // Type line 2
    for (int i = 0; i <= _targetIntro2.length; i++) {
      if (!mounted) return;
      setState(() {
        _introText = _targetIntro2.substring(0, i);
      });
      await Future.delayed(const Duration(milliseconds: 60));
    }
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted) return;
    setState(() {
      _step = 1; // Transition to Provider configuration screen
    });
  }

  void _finishOnboarding() async {
    // Save configuration
    final success = await ref.read(aiSettingsControllerProvider.notifier)
        .testAndSave(_apiKeyController.text.trim());

    if (success && mounted) {
      ref.invalidate(aiConfigStateProvider);
      setState(() {
        _step = 4; // Done splash outro
      });

      // Type outro
      final String outro = "That's all, Here you go.";
      for (int i = 0; i <= outro.length; i++) {
        if (!mounted) return;
        setState(() {
          _introText = outro.substring(0, i);
        });
        await Future.delayed(const Duration(milliseconds: 60));
      }
      await Future.delayed(const Duration(milliseconds: 1200));

      if (mounted) {
        context.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiSettingsControllerProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final fgMuted = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final fgSubtle = isDark ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF);

    // Render Typewriter splash screens
    if (_step == 0 || _step == 4) {
      return Scaffold(
        body: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _introText,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '_',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Render input configuration setup steps
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildSetupStep(state, theme, fgMuted, fgSubtle),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSetupStep(
    AiSettingsState state,
    ThemeData theme,
    Color fgMuted,
    Color fgSubtle,
  ) {
    if (_step == 1) {
      return Column(
        key: const ValueKey(1),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'STEP 1 / 3',
            style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          Text(
            'Choose your LLM provider',
            style: GoogleFonts.jetBrainsMono(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'The service that will power your career AI.',
            style: GoogleFonts.jetBrainsMono(color: fgMuted, fontSize: 13),
          ),
          const SizedBox(height: 32),
          DropdownButtonFormField<AIProvider>(
            value: state.provider,
            dropdownColor: theme.scaffoldBackgroundColor,
            style: GoogleFonts.jetBrainsMono(color: theme.colorScheme.onBackground, fontSize: 14),
            decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 8)),
            items: AIProvider.values.where((e) => e == AIProvider.openRouter).map((p) {
              return DropdownMenuItem(value: p, child: Text(p.displayName));
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                ref.read(aiSettingsControllerProvider.notifier).updateProvider(val);
              }
            },
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => setState(() => _step = 2),
            child: Text('Next Step ↵', style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold)),
          ),
        ],
      );
    }

    if (_step == 2) {
      return Column(
        key: const ValueKey(2),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'STEP 2 / 3',
            style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          Text(
            'Enter the model name',
            style: GoogleFonts.jetBrainsMono(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            'Paste the exact model identifier from your provider.',
            style: GoogleFonts.jetBrainsMono(color: fgMuted, fontSize: 13),
          ),
          const SizedBox(height: 32),
          TextFormField(
            initialValue: state.modelId,
            style: GoogleFonts.jetBrainsMono(fontSize: 14),
            decoration: const InputDecoration(hintText: 'e.g. google/gemini-2.5-pro'),
            onChanged: (val) {
              ref.read(aiSettingsControllerProvider.notifier).updateModelId(val);
            },
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _step = 1),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Back', style: GoogleFonts.jetBrainsMono()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => setState(() => _step = 3),
                  child: Text('Next ↵', style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      );
    }

    // Step 3: API Key
    return Column(
      key: const ValueKey(3),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'STEP 3 / 3',
          style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        const SizedBox(height: 16),
        Text(
          'Enter your API key',
          style: GoogleFonts.jetBrainsMono(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Text(
          'Your key stays in this local session only — never stored on external servers.',
          style: GoogleFonts.jetBrainsMono(color: fgMuted, fontSize: 13),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _apiKeyController,
          obscureText: _obscureKey,
          style: GoogleFonts.jetBrainsMono(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'sk-or-...',
            suffixIconConstraints: const BoxConstraints(),
            suffixIcon: TextButton(
              onPressed: () => setState(() => _obscureKey = !_obscureKey),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              child: Text(
                _obscureKey ? 'show' : 'hide',
                style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        if (state.error != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red.withAlpha(20),
              border: Border.all(color: Colors.red.withAlpha(50)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(state.error!, style: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 12)),
          ),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step = 2),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text('Back', style: GoogleFonts.jetBrainsMono()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: state.isLoading ? null : _finishOnboarding,
                child: state.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text('Finish ↵', style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Run tests to verify pass**

Run: `flutter test test/features/career_path/onboarding_screen_test.dart`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add test/features/career_path/onboarding_screen_test.dart app/lib/features/career_path/presentation/onboarding_screen.dart
git commit -m "feat: add OnboardingScreen with typewriter splash intro/outro animations"
```

---

### Task 4: Configure Onboarding Routing Setup

**Files:**
- Modify: `app/lib/core/router/app_router.dart`
- Modify: `app/test/widget_test.dart`

**Interfaces:**
- Consumes: `/onboarding` route path mapping

- [ ] **Step 1: Update app_router.dart redirect logic**

Update `app/lib/core/router/app_router.dart` to add `/onboarding` route mapping and direct unconfigured states:
```dart
<<<<
import '../../features/career_path/presentation/career_path_screen.dart';
import '../../features/career_path/presentation/node_details_screen.dart';
import '../../features/career_path/domain/repositories/storage_repository.dart';
import '../di/injection.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isSettings = state.matchedLocation == '/settings';
      
      try {
        final hasConfig = await ref.read(aiConfigStateProvider.future);
        if (!hasConfig && !isSettings) {
          return '/settings';
        }
        if (hasConfig && state.matchedLocation == '/') {
          final roadmap = await getIt<StorageRepository>().getRoadmap();
          if (roadmap != null) return '/path';
        }
      } catch (_) {
        if (!isSettings) return '/settings';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const InterviewScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        path: '/path',
        builder: (context, state) => const CareerPathScreen(),
        routes: [
          GoRoute(
            path: 'node/:nodeId',
            builder: (context, state) {
              final nodeId = state.pathParameters['nodeId']!;
              return NodeDetailsScreen(nodeId: nodeId);
            },
          ),
        ],
      ),
    ],
  );
});
====
import '../../features/career_path/presentation/career_path_screen.dart';
import '../../features/career_path/presentation/node_details_screen.dart';
import '../../features/career_path/presentation/onboarding_screen.dart';
import '../../features/career_path/domain/repositories/storage_repository.dart';
import '../di/injection.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isSettings = state.matchedLocation == '/settings';
      final isOnboarding = state.matchedLocation == '/onboarding';
      
      try {
        final hasConfig = await ref.read(aiConfigStateProvider.future);
        if (!hasConfig) {
          if (!isSettings && !isOnboarding) {
            return '/onboarding';
          }
        }
        if (hasConfig && state.matchedLocation == '/') {
          final roadmap = await getIt<StorageRepository>().getRoadmap();
          if (roadmap != null) return '/path';
        }
      } catch (_) {
        if (!isSettings && !isOnboarding) return '/onboarding';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const InterviewScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const AiSettingsScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/path',
        builder: (context, state) => const CareerPathScreen(),
        routes: [
          GoRoute(
            path: 'node/:nodeId',
            builder: (context, state) {
              final nodeId = state.pathParameters['nodeId']!;
              return NodeDetailsScreen(nodeId: nodeId);
            },
          ),
        ],
      ),
    ],
  );
});
>>>>
```

- [ ] **Step 2: Update Widget Test expectations to expect redirection to /onboarding**

Modify `app/test/widget_test.dart` around line 46:
```dart
<<<<
    // Verify we are redirected to Settings (since fake config is null)
    expect(find.text('AI Configuration'), findsOneWidget);
====
    // Verify we are redirected to Onboarding (since fake config is null)
    expect(find.byType(OnboardingScreen), findsOneWidget);
>>>>
```
Also add import:
`import 'package:careercraft/features/career_path/presentation/onboarding_screen.dart';`
at the top of `app/test/widget_test.dart`.

- [ ] **Step 3: Run the test suite**

Run: `flutter test`
Expected: PASS (all tests pass)

- [ ] **Step 4: Commit changes**

```bash
git add app/lib/core/router/app_router.dart app/test/widget_test.dart
git commit -m "feat: route unconfigured sessions to OnboardingScreen welcome typewriter path"
```
