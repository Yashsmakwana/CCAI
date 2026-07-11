import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/ai/domain/ai_provider.dart';
import 'ai_settings_controller.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  final _apiKeyController = TextEditingController();

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _testAndSave() async {
    final success = await ref.read(aiSettingsControllerProvider.notifier)
        .testAndSave(_apiKeyController.text.trim());
    
    if (success && mounted) {
      // Refresh global state so router can proceed
      ref.invalidate(aiConfigStateProvider);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuration saved!')),
      );
      // Wait a moment then go back to home/interview
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) context.go('/');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiSettingsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Configuration'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<AIProvider>(
              initialValue: state.provider,
              decoration: const InputDecoration(labelText: 'Provider'),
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
            const SizedBox(height: 16),
            TextFormField(
              initialValue: state.modelId,
              decoration: const InputDecoration(
                labelText: 'Model ID',
                helperText: 'e.g. meta-llama/llama-3-8b-instruct',
              ),
              onChanged: (val) {
                ref.read(aiSettingsControllerProvider.notifier).updateModelId(val);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _apiKeyController,
              decoration: const InputDecoration(
                labelText: 'API Key',
              ),
              obscureText: true,
            ),
            const SizedBox(height: 32),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(state.error!, style: const TextStyle(color: Colors.red)),
              ),
            if (state.connectionSuccess)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Connection successful!', style: TextStyle(color: Colors.green)),
              ),
            ElevatedButton(
              onPressed: state.isLoading ? null : _testAndSave,
              child: state.isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Test Connection & Save'),
            ),
          ],
        ),
      ),
    );
  }
}
