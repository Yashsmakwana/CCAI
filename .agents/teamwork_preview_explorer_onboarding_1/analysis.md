# Onboarding Screen & Typewriter Animation Investigation Report

This report documents the architectural design, state machine flow, form validation strategy, and risks/mitigations for implementing **R2. Welcome Onboarding Screen & Typewriter Animation (`OnboardingScreen`)** in Milestone 2.

---

## 1. Typewriter Animation State Machine Design

The typewriter animation needs to precisely execute a sequence of typing, deleting, and pausing operations. Since this is purely UI-driven, we can design a clean state machine managed via a `StatefulWidget` with async-based sequential executions using `Future.delayed`.

### State Transitions
The onboarding screen goes through three primary stages:
1. **Intro Splash Sequence**
2. **Setup Forms (Step 1, Step 2, Step 3)**
3. **Outro Splash Sequence**

Here is the flow chart of the state transitions:

```
[Start Onboarding]
       │
       ▼
[State: typingWelcome]  ── (types: "Welcome to CCAI") ──► [State: pauseWelcome]
                                                                │
                                                         (pauses 900ms)
                                                                │
                                                                ▼
[State: erasingWelcome] ── (deletes character-by-char) ──► [State: pauseErase]
                                                                │
                                                         (pauses 300ms)
                                                                │
                                                                ▼
[State: typingStarted]  ── (types: "Let's get you started") ─► [State: pauseStarted]
                                                                │
                                                         (pauses 1200ms)
                                                                │
                                                                ▼
                                                        [State: formStep1] (Provider Dropdown)
                                                                │
                                                           (clicks Next)
                                                                │
                                                                ▼
                                                        [State: formStep2] (Model ID Input)
                                                                │
                                                           (clicks Next)
                                                                │
                                                                ▼
                                                        [State: formStep3] (API Key Input)
                                                                │
                                                       (clicks Test & Save)
                                                                │
                                                                ▼
                                                        [State: savingSettings]
                                                                │
                                                      (testAndSave succeeds)
                                                                │
                                                                ▼
[State: typingOutro]    ── (types: "That's all, Here you go.") ─► [State: pauseOutro]
                                                                │
                                                         (pauses 1200ms)
                                                                │
                                                                ▼
                                                          [Redirect to "/"]
```

### Proposed State Machine Code Design
We can implement this with the following state enum and async runner inside a stateful widget. This provides absolute precision for pauses and transitions:

```dart
enum OnboardingState {
  typingWelcome,
  pauseWelcome,
  erasingWelcome,
  pauseErase,
  typingStarted,
  pauseStarted,
  step1,
  step2,
  step3,
  saving,
  typingOutro,
  pauseOutro,
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  OnboardingState _currentState = OnboardingState.typingWelcome;
  String _displayText = "";
  
  // Input controllers and visibility toggles
  final _modelController = TextEditingController();
  final _apiKeyController = TextEditingController();
  bool _obscureApiKey = true;
  int _currentStep = 1;

  @override
  void initState() {
    super.initState();
    _startIntroSequence();
  }

  @override
  void dispose() {
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  // Sequential execution runner for the Intro
  Future<void> _startIntroSequence() async {
    // 1. Type "Welcome to CCAI"
    _updateState(OnboardingState.typingWelcome);
    await _typeText("Welcome to CCAI", delay: const Duration(milliseconds: 80));
    
    // 2. Pause 900ms
    _updateState(OnboardingState.pauseWelcome);
    await _wait(const Duration(milliseconds: 900));
    
    // 3. Erase "Welcome to CCAI"
    _updateState(OnboardingState.erasingWelcome);
    await _eraseText(delay: const Duration(milliseconds: 40));
    
    // 4. Pause 300ms
    _updateState(OnboardingState.pauseErase);
    await _wait(const Duration(milliseconds: 300));
    
    // 5. Type "Let's get you started"
    _updateState(OnboardingState.typingStarted);
    await _typeText("Let's get you started", delay: const Duration(milliseconds: 80));
    
    // 6. Pause 1200ms
    _updateState(OnboardingState.pauseStarted);
    await _wait(const Duration(milliseconds: 1200));
    
    // 7. Transition to Step 1
    if (mounted) {
      setState(() {
        _currentState = OnboardingState.step1;
        _currentStep = 1;
      });
    }
  }

  // Sequential execution runner for the Outro
  Future<void> _startOutroSequence() async {
    // Dismiss keyboard first to avoid UI shifting during outro
    FocusScope.of(context).unfocus();
    
    _updateState(OnboardingState.typingOutro);
    setState(() {
      _displayText = "";
    });
    
    // 1. Type "That's all, Here you go."
    await _typeText("That's all, Here you go.", delay: const Duration(milliseconds: 80));
    
    // 2. Pause 1200ms
    _updateState(OnboardingState.pauseOutro);
    await _wait(const Duration(milliseconds: 1200));
    
    // 3. Navigate home
    if (mounted) {
      context.go('/');
    }
  }

  // Core typewriter typing loop
  Future<void> _typeText(String target, {required Duration delay}) async {
    for (int i = 1; i <= target.length; i++) {
      if (!mounted) return;
      setState(() {
        _displayText = target.substring(0, i);
      });
      await Future.delayed(delay);
    }
  }

  // Core typewriter erasing loop
  Future<void> _eraseText({required Duration delay}) async {
    final startText = _displayText;
    for (int i = startText.length - 1; i >= 0; i--) {
      if (!mounted) return;
      setState(() {
        _displayText = startText.substring(0, i);
      });
      await Future.delayed(delay);
    }
  }

  Future<void> _wait(Duration duration) async {
    if (!mounted) return;
    await Future.delayed(duration);
  }

  void _updateState(OnboardingState state) {
    if (mounted) {
      setState(() {
        _currentState = state;
      });
    }
  }
  
  // ... build method and helper functions below
}
```

---

## 2. Form Validation & Controller Integration

The form validation and state settings must be integrated with the existing `aiSettingsControllerProvider` located at `app/lib/features/settings/presentation/ai_settings_controller.dart`.

### Local Validation Strategy
1. **Step 1 (Provider Dropdown)**: No validation is needed since it's populated dynamically from the enum and cannot be empty or null (defaults to `AIProvider.openRouter`).
2. **Step 2 (Model ID)**: The model ID text input must not be empty. We will validate this on clicking "Next". If it is empty, a local validation error string will display inline.
3. **Step 3 (API Key)**: The API key must not be empty. If empty, the field will display an error inline, or the controller's validation failure will handle displaying the state error.

### Integration with `aiSettingsControllerProvider`
To update and verify settings:
- Update Provider: `ref.read(aiSettingsControllerProvider.notifier).updateProvider(selectedProvider)`
- Update Model ID: `ref.read(aiSettingsControllerProvider.notifier).updateModelId(modelIdText)`
- Test and Save:
  ```dart
  final controller = ref.read(aiSettingsControllerProvider.notifier);
  final success = await controller.testAndSave(_apiKeyController.text.trim());
  if (success && mounted) {
    // Invalidate state to clear router guards
    ref.invalidate(aiConfigStateProvider);
    // Move to outro sequence
    _startOutroSequence();
  }
  ```

### Transition & Step Render Strategy
We will render steps inside an `AnimatedCrossFade` to transition between the splash screens and the setup form. The setup form will use an `AnimatedSwitcher` to animate changes between Steps 1, 2, and 3:

```dart
@override
Widget build(BuildContext context) {
  final state = ref.watch(aiSettingsControllerProvider);
  final theme = Theme.of(context);
  
  // Decide whether to show splash view or form view
  final showSplash = _currentState == OnboardingState.typingWelcome ||
                     _currentState == OnboardingState.pauseWelcome ||
                     _currentState == OnboardingState.erasingWelcome ||
                     _currentState == OnboardingState.pauseErase ||
                     _currentState == OnboardingState.typingStarted ||
                     _currentState == OnboardingState.pauseStarted ||
                     _currentState == OnboardingState.typingOutro ||
                     _currentState == OnboardingState.pauseOutro;

  return Scaffold(
    body: SafeArea(
      child: Center(
        child: AnimatedCrossFade(
          duration: const Duration(milliseconds: 400),
          crossFadeState: showSplash ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          firstChild: _buildSplashView(),
          secondChild: _buildFormView(state, theme),
        ),
      ),
    ),
  );
}

Widget _buildSplashView() {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        _displayText,
        style: GoogleFonts.jetBrainsMono(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(width: 4),
      const BlinkingCursor(),
    ],
  );
}

Widget _buildFormView(AISettingsState state, ThemeData theme) {
  return ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 500),
    child: Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Step progress indicator
          Text(
            'STEP $_currentStep OF 3',
            style: GoogleFonts.jetBrainsMono(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 24),
          
          // Form display switcher
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: KeyedSubtree(
              key: ValueKey(_currentStep),
              child: _buildStepContent(state, theme),
            ),
          ),
        ],
      ),
    ),
  );
}
```

---

## 3. Risks & Concerns

We identified several potential execution risks and designed concrete mitigations:

1. **Async Settings Pre-population Race Condition**:
   - *Risk*: `AISettingsController` loads existing settings asynchronously from storage when created. If the user completes the intro typing animation quickly and is shown Step 2, the `modelId` text input might initially be empty and then suddenly update or stay out-of-sync because of how `initialValue` behaves in Flutter `TextFormField` (it does not rebuild text dynamically if state updates after initialization).
   - *Mitigation*: Instead of using `initialValue` for Model ID, control the input field with `_modelController` and synchronize it via a Riverpod listener:
     ```dart
     ref.listen<AISettingsState>(aiSettingsControllerProvider, (prev, next) {
       if (prev?.modelId != next.modelId && _modelController.text != next.modelId) {
         _modelController.text = next.modelId;
       }
     });
     ```
     This ensures changes loaded from database are instantly populated correctly.

2. **Keyboard Artifacts during Transitions**:
   - *Risk*: When transitioning from Step 3 (API Key text input) to the Outro splash screen, the onscreen keyboard will stay open unless explicitly dismissed, leading to a cluttered and distorted screen presentation.
   - *Mitigation*: Ensure `FocusScope.of(context).unfocus()` is called immediately when initiating `_startOutroSequence()`.

3. **Typewriter Centering Layout Jitter**:
   - *Risk*: Centering short text as it types cause the text bounds to shift constantly outward, creating horizontal jitter in the characters.
   - *Mitigation*: Wrap the typing container in a fixed-size container, or align the text to the left within the center-aligned view. For instance, using a `SizedBox` with a fixed height and center-left text alignment prevents sizing shifts.

4. **GoRouter Redirect Guard Lifecycle**:
   - *Risk*: GoRouter uses the `aiConfigStateProvider` to block access to other screens. If `aiConfigStateProvider` is not invalidated or if the router doesn't re-evaluate redirects, the user might get stuck on the onboarding redirect loop.
   - *Mitigation*: Immediately invalidate the provider: `ref.invalidate(aiConfigStateProvider)` on save success. Because the router listens to route location changes, executing `context.go('/')` will trigger the GoRouter redirect check, which will see the new configuration validated, and successfully let the user through.

---

## 4. UI Style Alignment

To maintain styling consistency with `ai_settings_screen.dart` and `interview_screen.dart`:
- **Typography**: Apply `GoogleFonts.jetBrainsMono` to all text displays.
- **Button Themes**: Use `ElevatedButton` matching the theme's default styles (solid foreground/background, 8dp border radius, uppercase or mono-styled action indicators like `Test Connection & Save ↵`).
- **Obscured Text Button**: Match the "show/hide" toggle style on the API key using a flat `TextButton` with `fgSubtle` color, aligned inside the TextField's `suffixIcon` slot.
