import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/ai/domain/ai_provider.dart';
import 'ai_settings_controller.dart';
import '../../../../core/di/injection.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  late final TextEditingController _modelController;
  late final TextEditingController _apiKeyController;
  late final TextEditingController _tavilyKeyController;
  bool _obscureApiKey = true;
  bool _obscureTavilyKey = true;

  @override
  void initState() {
    super.initState();
    _modelController = TextEditingController();
    _apiKeyController = TextEditingController();
    _tavilyKeyController = TextEditingController();

    // Populate initial text controllers from state post-frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final state = ref.read(aiSettingsControllerProvider);
        _modelController.text = state.modelId;
        _apiKeyController.text = state.apiKey;
        _tavilyKeyController.text = state.tavilyApiKey;
      }
    });
  }

  @override
  void dispose() {
    _modelController.dispose();
    _apiKeyController.dispose();
    _tavilyKeyController.dispose();
    super.dispose();
  }

  void _testAndSave() async {
    final success = await ref.read(aiSettingsControllerProvider.notifier)
        .testAndSave(
          _apiKeyController.text.trim(),
          tavilyApiKey: _tavilyKeyController.text.trim(),
        );
    
    if (success && mounted) {
      ref.invalidate(aiConfigStateProvider);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Configuration saved successfully!',
            style: GoogleFonts.jetBrainsMono(fontSize: 12),
          ),
          backgroundColor: Theme.of(context).primaryColor,
        ),
      );
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) context.go('/');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiSettingsControllerProvider);
    final theme = Theme.of(context);
    final fgMuted = theme.fgMuted;
    final fgSubtle = theme.fgSubtle;
    final accent = theme.accent;

    // Reactively update controller text when credentials arrive from async store read
    ref.listen<AISettingsState>(aiSettingsControllerProvider, (prev, next) {
      if (_modelController.text != next.modelId && (prev == null || prev.modelId != next.modelId)) {
        _modelController.text = next.modelId;
      }
      if (_apiKeyController.text != next.apiKey && (prev == null || prev.apiKey != next.apiKey)) {
        _apiKeyController.text = next.apiKey;
      }
      if (_tavilyKeyController.text != next.tavilyApiKey && (prev == null || prev.tavilyApiKey != next.tavilyApiKey)) {
        _tavilyKeyController.text = next.tavilyApiKey;
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Configuration'),
        centerTitle: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Steps indicator styled like SetupScreen
                Text(
                  'SETUP STAGE',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: fgSubtle,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Prompt
                Text(
                  'Configure your AI engine',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'These credentials are saved locally in your secure app storage.',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: fgMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // LLM Provider (Dropdown)
                Text(
                  'LLM Provider',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: fgMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                DropdownButtonFormField<AIProvider>(
                  initialValue: state.provider,
                  dropdownColor: theme.scaffoldBackgroundColor,
                  icon: Icon(Icons.arrow_drop_down, color: fgMuted),
                  style: GoogleFonts.jetBrainsMono(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14,
                  ),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                  items: AIProvider.values.where((e) => e == AIProvider.openRouter).map((p) {
                    return DropdownMenuItem(
                      value: p,
                      child: Text(p.displayName),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      ref.read(aiSettingsControllerProvider.notifier).updateProvider(val);
                    }
                  },
                ),
                const SizedBox(height: 24),

                // Model ID
                Text(
                  'Model ID',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: fgMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextFormField(
                  controller: _modelController,
                  style: GoogleFonts.jetBrainsMono(fontSize: 14),
                  decoration: const InputDecoration(
                    hintText: 'e.g. google/gemini-2.5-pro',
                    helperText: 'Enter the exact model identifier from the provider.',
                  ),
                  onChanged: (val) {
                    ref.read(aiSettingsControllerProvider.notifier).updateModelId(val);
                  },
                ),
                const SizedBox(height: 24),

                // API Key
                Text(
                  'API Key',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: fgMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextField(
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
                ),
                const SizedBox(height: 24),

                // Tavily API Key
                Text(
                  'Tavily API Key (Optional for Search/Deep Research)',
                  style: GoogleFonts.jetBrainsMono(
                    textStyle: TextStyle(
                      color: fgMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextField(
                  controller: _tavilyKeyController,
                  obscureText: _obscureTavilyKey,
                  style: GoogleFonts.jetBrainsMono(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'tvly-...',
                    suffixIconConstraints: const BoxConstraints(),
                    suffixIcon: TextButton(
                      onPressed: () {
                        setState(() {
                          _obscureTavilyKey = !_obscureTavilyKey;
                        });
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        _obscureTavilyKey ? 'show' : 'hide',
                        style: GoogleFonts.jetBrainsMono(
                          color: fgSubtle,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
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
                    child: Text(
                      state.error!,
                      style: GoogleFonts.jetBrainsMono(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],

                if (state.connectionSuccess) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: accent.withAlpha(20),
                      border: Border.all(color: accent.withAlpha(50)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Connection verified successfully.',
                      style: GoogleFonts.jetBrainsMono(
                        color: accent,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],

                ElevatedButton(
                  onPressed: state.isLoading ? null : _testAndSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.onSurface,
                    foregroundColor: theme.scaffoldBackgroundColor,
                  ),
                  child: state.isLoading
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
                          'Test Connection & Save ↵',
                          style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
