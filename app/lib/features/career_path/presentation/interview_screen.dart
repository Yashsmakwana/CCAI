import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'interview_controller.dart';
import 'leet_shifter_text.dart';
import '../domain/entities/research_policy.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../chat_history/presentation/widgets/chat_sidebar.dart';
import '../../chat_history/presentation/providers/chat_session_notifier.dart';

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
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _roleController.dispose();
    _proficiencyController.dispose();
    _skillsController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;
    ref.read(interviewControllerProvider.notifier).sendMessage(message);
    _messageController.clear();
    _scrollToBottom();
  }

  Future<void> _generateRoadmap() async {
    await ref.read(interviewControllerProvider.notifier).generateRoadmap();
    if (mounted && ref.read(interviewControllerProvider).status == InterviewStatus.roadmapReady) {
      context.go('/path');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(interviewControllerProvider);
    final theme = Theme.of(context);
    final fgMuted = theme.fgMuted;
    final fgSubtle = theme.fgSubtle;
    final fgFaint = theme.fgFaint;
    final accent = theme.accent;
    final bubbleUserBg = theme.bubbleUserBg;
    final bubbleUserFg = theme.bubbleUserFg;

    // Auto-scroll to bottom on new messages & auto-redirect when roadmap is ready
    ref.listen<InterviewState>(interviewControllerProvider, (prev, next) {
      if (prev?.chatHistory.length != next.chatHistory.length || next.isLoading) {
        _scrollToBottom();
      }
      if (next.status == InterviewStatus.roadmapReady) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/path');
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, size: 20),
          onPressed: () => context.go('/'),
        ),
        title: Row(
          children: [
            const Text('CCAI'),
            const SizedBox(width: 8),
            Text('•', style: TextStyle(color: fgSubtle)),
            const SizedBox(width: 8),
            Text('CAREER STRATEGIST', style: GoogleFonts.jetBrainsMono(color: fgSubtle, fontSize: 11)),
          ],
        ),
        actions: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'live',
                style: GoogleFonts.jetBrainsMono(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            Positioned.fill(
        child: Column(
          children: [
            // Error Banner
            if (state.error != null)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha(20),
                  border: Border(
                    bottom: BorderSide(color: Colors.red.withAlpha(50)),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text(
                  state.error!,
                  style: GoogleFonts.jetBrainsMono(color: Colors.redAccent, fontSize: 12),
                ),
              ),

            // Chat Messages List
            Expanded(
              child: state.chatHistory.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Hi, I'm CCAI.",
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Tell me about yourself — what excites you?",
                            style: GoogleFonts.jetBrainsMono(
                              color: fgMuted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(20),
                      itemCount: state.chatHistory.length,
                      itemBuilder: (context, index) {
                        final message = state.chatHistory[index];
                        final isUser = message['role'] == 'user';
                        final content = message['content'] ?? '';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 24.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                            children: [
                              if (!isUser) ...[
                                Text(
                                  'AI',
                                  style: GoogleFonts.jetBrainsMono(
                                    color: accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 12),
                              ],
                              Flexible(
                                child: Container(
                                  padding: isUser
                                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 10)
                                      : EdgeInsets.zero,
                                  decoration: isUser
                                      ? BoxDecoration(
                                          color: bubbleUserBg,
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(18),
                                            topRight: Radius.circular(18),
                                            bottomLeft: Radius.circular(18),
                                            bottomRight: Radius.circular(4),
                                          ),
                                        )
                                      : null,
                                  child: _buildMessageContent(
                                    context,
                                    isUser,
                                    content,
                                    theme,
                                    bubbleUserFg,
                                  ),
                                ),
                              ),
                            ],
                          ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0, duration: 300.ms, curve: Curves.easeOutCubic),
                        );
                      },
                    ),
            ),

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
                      text: 'thinking...',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgSubtle,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

            // Contextual Form / Input States
            if (state.status == InterviewStatus.requiresCriticalDetails)
              _CriticalDetailsForm(
                roleController: _roleController,
                proficiencyController: _proficiencyController,
                skillsController: _skillsController,
                fgMuted: fgMuted,
                onSubmit: () => ref.read(interviewControllerProvider.notifier).provideCriticalDetails(
                      targetRole: _roleController.text,
                      currentProficiency: _proficiencyController.text,
                      skills: _skillsController.text,
                    ),
              )
            else if (state.status == InterviewStatus.generationAvailable)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'All essentials collected.',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    // Research Policy Selector
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        children: ResearchPolicy.list.map((policy) {
                          final isSelected = state.researchPolicy.type == policy.type;
                          return InkWell(
                            onTap: state.isLoading
                                ? null
                                : () => ref.read(interviewControllerProvider.notifier).selectResearchPolicy(policy),
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.15)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context).colorScheme.primary
                                            : Theme.of(context).colorScheme.outline,
                                        width: 2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? Center(
                                            child: Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Theme.of(context).colorScheme.primary,
                                              ),
                                            ),
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          policy.name,
                                          style: GoogleFonts.jetBrainsMono(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: isSelected
                                                ? Theme.of(context).colorScheme.primary
                                                : Theme.of(context).colorScheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          policy.description,
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 10,
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: state.isLoading ? null : _generateRoadmap,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(
                        'Generate My Path ↵',
                        style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
                      ),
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
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Synthesizing personalized path...',
                      style: GoogleFonts.jetBrainsMono(
                        color: fgMuted,
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              )
            else
              // Custom Textbox Input Area matching ChatScreen.tsx
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: fgFaint, width: 1),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        maxLines: 4,
                        minLines: 1,
                        style: GoogleFonts.jetBrainsMono(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Type your response...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          hintStyle: GoogleFonts.jetBrainsMono(color: fgSubtle),
                        ),
                        onSubmitted: state.isLoading ? null : (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: state.isLoading ? null : _send,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: accent,
                      ),
                      child: Text(
                        'send ↵',
                        style: GoogleFonts.jetBrainsMono(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
            ],
          ),
        ),

            // Slim Chat Sidebar overlay
            ChatSidebar(
              feature: 'career_path',
              onSessionSelected: (sessionId) {
                ref.read(chatSessionNotifierProvider.notifier).setActiveSession(sessionId);
                ref.read(interviewControllerProvider.notifier).loadSession(sessionId);
              },
              onNewSession: () async {
                final notifier = ref.read(chatSessionNotifierProvider.notifier);
                final session = await notifier.createNewSession(
                  feature: 'career_path',
                  title: 'Career Strategist ${DateTime.now().day}/${DateTime.now().month}',
                  iconName: 'route',
                );
                ref.read(interviewControllerProvider.notifier).loadSession(session.id);
              },
              onFork: () async {
                final forked = await ref.read(chatSessionNotifierProvider.notifier).forkActiveSession();
                if (forked != null) {
                  ref.read(interviewControllerProvider.notifier).loadSession(forked.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageContent(
    BuildContext context,
    bool isUser,
    String content,
    ThemeData theme,
    Color bubbleUserFg,
  ) {
    if (isUser) {
      return Text(
        content,
        style: GoogleFonts.jetBrainsMono(
          color: bubbleUserFg,
          fontSize: 13,
          height: 1.5,
        ),
      );
    }

    final parsed = ChatMessageParser.parse(content);
    final thought = parsed.$1;
    final bodyText = parsed.$2;

    final bodyWidget = Text(
      bodyText,
      style: GoogleFonts.jetBrainsMono(
        color: theme.colorScheme.onSurface,
        fontSize: 13,
        height: 1.5,
      ),
    );

    if (thought != null && thought.isNotEmpty) {
      return _CollapsibleThoughtWidget(
        thought: thought,
        child: bodyWidget,
      );
    }

    return bodyWidget;
  }
}

class _CriticalDetailsForm extends StatelessWidget {
  final TextEditingController roleController;
  final TextEditingController proficiencyController;
  final TextEditingController skillsController;
  final Color fgMuted;
  final VoidCallback onSubmit;

  const _CriticalDetailsForm({
    required this.roleController,
    required this.proficiencyController,
    required this.skillsController,
    required this.fgMuted,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outline)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'CRITICAL SPECIFICATIONS REQUIRED',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: fgMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: roleController,
            style: GoogleFonts.jetBrainsMono(fontSize: 13),
            decoration: const InputDecoration(labelText: 'Target role'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: proficiencyController,
            style: GoogleFonts.jetBrainsMono(fontSize: 13),
            decoration: const InputDecoration(labelText: 'Current proficiency'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: skillsController,
            style: GoogleFonts.jetBrainsMono(fontSize: 13),
            decoration: const InputDecoration(
              labelText: 'Skills, separated by commas',
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onSubmit,
            child: Text(
              'Continue to My Path ↵',
              style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatMessageParser {
  /// Extracts the content of `<thought>...</thought>` tags, returning both the thought and remaining message body.
  static (String? thought, String content) parse(String content) {
    if (!content.contains('<thought>')) {
      return (null, content);
    }

    final startIndex = content.indexOf('<thought>');
    final endIndex = content.indexOf('</thought>');
    if (endIndex > startIndex) {
      final thought = content.substring(startIndex + 9, endIndex).trim();
      final remaining = (content.substring(0, startIndex) + content.substring(endIndex + 10)).trim();
      return (thought, remaining);
    }

    return (null, content);
  }
}

class _CollapsibleThoughtWidget extends StatefulWidget {
  final String thought;
  final Widget child;

  const _CollapsibleThoughtWidget({
    required this.thought,
    required this.child,
  });

  @override
  State<_CollapsibleThoughtWidget> createState() => _CollapsibleThoughtWidgetState();
}

class _CollapsibleThoughtWidgetState extends State<_CollapsibleThoughtWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.accent;
    final fgMuted = theme.fgMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              border: Border.all(color: accent.withValues(alpha: 0.15)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_right,
                  size: 14,
                  color: accent,
                ),
                const SizedBox(width: 4),
                Text(
                  _isExpanded ? 'thinking v' : 'thinking >',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isExpanded) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.15),
              border: Border(
                left: BorderSide(color: accent.withValues(alpha: 0.25), width: 3),
              ),
            ),
            child: Text(
              widget.thought,
              style: GoogleFonts.jetBrainsMono(
                color: fgMuted,
                fontSize: 11,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        widget.child,
      ],
    );
  }
}
