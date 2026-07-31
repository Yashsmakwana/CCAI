import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/logger/app_logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/ai/domain/ai_provider.dart';
import '../../../core/ai/application/credential_saver.dart';
import '../../../core/ai/domain/ai_model_config.dart';
import '../../../core/di/injection.dart';
import 'package:flutter_animate/flutter_animate.dart';
/// The visual phases of the onboarding wizard.
///
/// Controls which view is rendered: the intro/outro typewriter splash,
/// or the multi-step configuration form.
enum OnboardingView {
  introSplash,
  formSteps,
  outroSplash,
}

/// A multi-step onboarding wizard that collects AI provider configuration.
///
/// Displays a typewriter splash intro, walks the user through provider
/// selection, model ID entry, and API key input, then plays an outro
/// splash before redirecting to the main application.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  OnboardingView _view = OnboardingView.introSplash;
  int _currentStep = 1;

  final _modelController = TextEditingController();
  final _apiKeyController = TextEditingController();
  bool _obscureApiKey = true;

  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  AIProvider _selectedProvider = AIProvider.openRouter;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        final config = await ref.read(aiConfigRepositoryProvider).getConfig();
        if (config != null && mounted) {
          _modelController.text = config.modelId;
          setState(() {
            _selectedProvider = config.provider;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _runOutroSequence() {
    FocusScope.of(context).unfocus();
    if (mounted) {
      setState(() {
        _view = OnboardingView.outroSplash;
      });
    }
  }

  void _navigateToHome() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        try {
          context.go('/');
        } catch (e) {
          appLogger.d("GoRouter navigation fallback", error: e);
        }
      }
    });
  }

  Future<void> _finishAndSave() async {
    if (!(_step3FormKey.currentState?.validate() ?? false)) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final apiKey = _apiKeyController.text.trim();
    final modelId = _modelController.text.trim();
    final config = AIModelConfig(
      provider: _selectedProvider,
      modelId: modelId.isEmpty ? 'meta-llama/llama-3-8b-instruct' : modelId,
    );

    try {
      final success = await ref.read(credentialSaverProvider).testAndSave(
        config: config,
        apiKey: apiKey,
      );
      
      if (success) {
        ref.invalidate(aiConfigStateProvider);
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          _runOutroSequence();
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _error = 'Connection failed. Check API key and model ID.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fgMuted = theme.fgMuted;
    final fgSubtle = theme.fgSubtle;
    final accent = theme.accent;

    final showSplash = _view == OnboardingView.introSplash || _view == OnboardingView.outroSplash;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: AnimatedCrossFade(
              duration: const Duration(milliseconds: 400),
              crossFadeState: showSplash ? CrossFadeState.showFirst : CrossFadeState.showSecond,
              firstChild: _view == OnboardingView.introSplash
                  ? TypewriterIntroView(
                      onFinished: () {
                        setState(() {
                          _view = OnboardingView.formSteps;
                        });
                      },
                    )
                  : TypewriterOutroView(
                      onFinished: _navigateToHome,
                    ),
              secondChild: _buildFormView(theme, fgMuted, fgSubtle, accent),
            ),
          ),
        ),
      ),
    );
  }



  Widget _buildFormView(
    ThemeData theme,
    Color fgMuted,
    Color fgSubtle,
    Color accent,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Progress bars
              Row(
                children: List.generate(3, (index) {
                  final stepNum = index + 1;
                  final isActive = stepNum == _currentStep;
                  final isCompleted = stepNum < _currentStep;
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: EdgeInsets.only(right: index < 2 ? 8.0 : 0.0),
                      decoration: BoxDecoration(
                        color: isActive
                            ? accent
                            : (isCompleted ? accent.withAlpha(128) : fgSubtle.withAlpha(51)),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              
              Text(
                'STEP $_currentStep OF 3',
                style: GoogleFonts.jetBrainsMono(
                  textStyle: TextStyle(
                    color: fgSubtle,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: KeyedSubtree(
                  key: ValueKey(_currentStep),
                  child: _buildStepContent(theme, fgMuted, fgSubtle, accent)
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .slideX(begin: 0.05, end: 0, duration: 300.ms, curve: Curves.easeOut),
                ),
              ),
              const SizedBox(height: 32),

              // Button row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 1)
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () {
                              setState(() {
                                _currentStep--;
                              });
                            },
                      child: Text(
                        'Back',
                        style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_currentStep == 1) {
                              setState(() {
                                _currentStep = 2;
                              });
                            } else if (_currentStep == 2) {
                              if (_step2FormKey.currentState?.validate() ?? false) {
                                setState(() {
                                  _currentStep = 3;
                                });
                              }
                            } else if (_currentStep == 3) {
                              _finishAndSave();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.onSurface,
                      foregroundColor: theme.scaffoldBackgroundColor,
                    ),
                    child: _currentStep == 3 && _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.scaffoldBackgroundColor,
                              ),
                            ),
                          )
                        : Text(
                            _currentStep == 3 ? 'Finish & Save ↵' : 'Next ↵',
                            style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(
    ThemeData theme,
    Color fgMuted,
    Color fgSubtle,
    Color accent,
  ) {
    switch (_currentStep) {
      case 1:
        return Column(
          key: const ValueKey(1),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Select Provider',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This determines the backend engine used for generating career roadmaps.',
              style: GoogleFonts.jetBrainsMono(
                color: fgMuted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<AIProvider>(
              initialValue: _selectedProvider,
              dropdownColor: theme.scaffoldBackgroundColor,
              icon: Icon(Icons.arrow_drop_down, color: fgMuted),
              style: GoogleFonts.jetBrainsMono(
                color: theme.colorScheme.onSurface,
                fontSize: 14,
              ),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              items: AIProvider.values.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Text(p.displayName),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedProvider = val;
                  });
                }
              },
            ),
          ],
        );
      case 2:
        return Form(
          key: _step2FormKey,
          child: Column(
            key: const ValueKey(2),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter Model Name',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose the specific LLM model ID configured on your provider.',
                style: GoogleFonts.jetBrainsMono(
                  color: fgMuted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _modelController,
                style: GoogleFonts.jetBrainsMono(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'e.g. google/gemini-2.5-pro',
                  helperText: 'Enter the exact model identifier from the provider.',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Model ID is required';
                  }
                  return null;
                },
              ),
            ],
          ),
        );
      case 3:
        return Form(
          key: _step3FormKey,
          child: Column(
            key: const ValueKey(3),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter your API Key',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Saved locally in your secure app storage. Never transmitted to CCAI servers.',
                style: GoogleFonts.jetBrainsMono(
                  color: fgMuted,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _apiKeyController,
                obscureText: _obscureApiKey,
                style: GoogleFonts.jetBrainsMono(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'sk-or-...',
                  suffixIconConstraints: const BoxConstraints(),
                  suffixIcon: TextButton(
                    onPressed: () {
                      setState(() {
                        _obscureApiKey = !_obscureApiKey;
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      _obscureApiKey ? 'show' : 'hide',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgSubtle,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'API Key is required';
                  }
                  return null;
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(20),
                    border: Border.all(color: Colors.red.withAlpha(50)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: GoogleFonts.jetBrainsMono(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

/// A blinking terminal-style block cursor widget.
///
/// Blinks at 500ms intervals using a periodic timer.
/// Accepts an optional [color] parameter; defaults to emerald green.
class BlinkingCursor extends StatefulWidget {
  /// The color of the cursor block.
  final Color? color;

  const BlinkingCursor({super.key, this.color});

  @override
  State<BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<BlinkingCursor> {
  Timer? _timer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          _visible = !_visible;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cursorColor = widget.color ?? (isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A));
    return Opacity(
      opacity: _visible ? 1.0 : 0.0,
      child: Container(
        width: 8,
        height: 24,
        color: cursorColor,
      ),
    );
  }
}

class TypewriterIntroView extends StatefulWidget {
  final VoidCallback onFinished;

  const TypewriterIntroView({super.key, required this.onFinished});

  @override
  State<TypewriterIntroView> createState() => _TypewriterIntroViewState();
}

class _TypewriterIntroViewState extends State<TypewriterIntroView> {
  String _displayText = "";
  Timer? _timer;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _runSequence();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _finish() {
    if (_isFinished) return;
    _isFinished = true;
    _timer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onFinished();
    });
  }

  Future<void> _wait(Duration duration) {
    final completer = Completer<void>();
    _timer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  Future<void> _typeText(String text, Duration speed) {
    final completer = Completer<void>();
    int charIndex = 1;
    _timer?.cancel();
    _timer = Timer.periodic(speed, (timer) {
      if (!mounted || _isFinished) {
        timer.cancel();
        return;
      }
      setState(() {
        _displayText = text.substring(0, charIndex);
      });
      if (charIndex >= text.length) {
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
      } else {
        charIndex++;
      }
    });
    return completer.future;
  }

  Future<void> _eraseText(Duration speed) {
    final completer = Completer<void>();
    final startText = _displayText;
    int charIndex = startText.length - 1;
    _timer?.cancel();
    if (charIndex < 0) {
      completer.complete();
      return completer.future;
    }
    _timer = Timer.periodic(speed, (timer) {
      if (!mounted || _isFinished) {
        timer.cancel();
        return;
      }
      setState(() {
        _displayText = startText.substring(0, charIndex);
      });
      if (charIndex <= 0) {
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
      } else {
        charIndex--;
      }
    });
    return completer.future;
  }

  Future<void> _runSequence() async {
    await _typeText("Welcome to CCAI", const Duration(milliseconds: 40));
    await _wait(const Duration(milliseconds: 600));
    if (!mounted || _isFinished) return;
    await _eraseText(const Duration(milliseconds: 25));
    await _wait(const Duration(milliseconds: 200));
    if (!mounted || _isFinished) return;
    await _typeText("Let's get you started", const Duration(milliseconds: 40));
    await _wait(const Duration(milliseconds: 800));
    if (mounted && !_isFinished) {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final containerWidth = screenWidth > 500 ? 400.0 : screenWidth * 0.9;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: containerWidth,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: _displayText,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: EdgeInsets.only(left: 4.0),
                        child: BlinkingCursor(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Tap anywhere to skip",
              style: GoogleFonts.jetBrainsMono(
                color: Theme.of(context).fgSubtle.withAlpha(120),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TypewriterOutroView extends StatefulWidget {
  final VoidCallback onFinished;

  const TypewriterOutroView({super.key, required this.onFinished});

  @override
  State<TypewriterOutroView> createState() => _TypewriterOutroViewState();
}

class _TypewriterOutroViewState extends State<TypewriterOutroView> {
  String _displayText = "";
  Timer? _timer;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    _runSequence();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _finish() {
    if (_isFinished) return;
    _isFinished = true;
    _timer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onFinished();
    });
  }

  Future<void> _runSequence() async {
    final text = "That's all, Here you go.";
    int charIndex = 1;
    _timer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!mounted || _isFinished) {
        timer.cancel();
        return;
      }
      setState(() {
        _displayText = text.substring(0, charIndex);
      });
      if (charIndex >= text.length) {
        timer.cancel();
        _timer = Timer(const Duration(milliseconds: 800), () {
          _finish();
        });
      } else {
        charIndex++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final containerWidth = screenWidth > 500 ? 400.0 : screenWidth * 0.9;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: containerWidth,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: _displayText,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: EdgeInsets.only(left: 4.0),
                        child: BlinkingCursor(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Tap anywhere to skip",
              style: GoogleFonts.jetBrainsMono(
                color: Theme.of(context).fgSubtle.withAlpha(120),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
