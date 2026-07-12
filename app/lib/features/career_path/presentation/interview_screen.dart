import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'interview_controller.dart';

class InterviewScreen extends ConsumerStatefulWidget {
  const InterviewScreen({super.key});

  @override
  ConsumerState<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends ConsumerState<InterviewScreen> {
  final _messageController = TextEditingController();
  final _roleController = TextEditingController();
  final _proficiencyController = TextEditingController();
  final _skillsController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    _roleController.dispose();
    _proficiencyController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _send() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    ref.read(interviewControllerProvider.notifier).sendMessage(message);
    _messageController.clear();
  }

  Future<void> _generateRoadmap() async {
    await ref.read(interviewControllerProvider.notifier).generateRoadmap();
    if (mounted && ref.read(interviewControllerProvider).status == InterviewStatus.roadmapReady) {
      context.go('/path');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interviewControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career DNA Interview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.error != null)
            Container(
              color: Colors.red.withAlpha(51),
              padding: const EdgeInsets.all(8),
              child: Text(state.error!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.chatHistory.length,
              itemBuilder: (context, index) {
                final message = state.chatHistory[index];
                final isUser = message['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey[800],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(message['content'] ?? ''),
                  ),
                );
              },
            ),
          ),
          if (state.isLoading) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
          if (state.status == InterviewStatus.requiresCriticalDetails)
            _CriticalDetailsForm(
              roleController: _roleController,
              proficiencyController: _proficiencyController,
              skillsController: _skillsController,
              onSubmit: () => ref.read(interviewControllerProvider.notifier).provideCriticalDetails(
                    targetRole: _roleController.text,
                    currentProficiency: _proficiencyController.text,
                    skills: _skillsController.text,
                  ),
            )
          else if (state.status == InterviewStatus.generationAvailable)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'I have enough information to build your first personalized career path.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: state.isLoading ? null : _generateRoadmap,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: const Text('Generate My Path'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: state.isLoading
                        ? null
                        : () => ref.read(interviewControllerProvider.notifier).personalizeFurther(),
                    child: const Text('Personalize Further'),
                  ),
                ],
              ),
            )
          else if (state.status == InterviewStatus.generating)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('Generating Roadmap...', style: TextStyle(fontStyle: FontStyle.italic)),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(hintText: 'Type your answer...'),
                      onSubmitted: state.isLoading ? null : (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: state.isLoading ? null : _send,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CriticalDetailsForm extends StatelessWidget {
  final TextEditingController roleController;
  final TextEditingController proficiencyController;
  final TextEditingController skillsController;
  final VoidCallback onSubmit;

  const _CriticalDetailsForm({
    required this.roleController,
    required this.proficiencyController,
    required this.skillsController,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(controller: roleController, decoration: const InputDecoration(labelText: 'Target role')),
          TextField(controller: proficiencyController, decoration: const InputDecoration(labelText: 'Current proficiency')),
          TextField(controller: skillsController, decoration: const InputDecoration(labelText: 'Skills, separated by commas')),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: onSubmit, child: const Text('Continue to My Path')),
        ],
      ),
    );
  }
}
