import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:careercraft/core/theme/app_theme.dart';
import 'package:careercraft/features/chat_history/domain/entities/chat_session.dart';
import 'package:careercraft/features/chat_history/presentation/providers/chat_session_notifier.dart';

/// @repograph
/// version: 1
/// node: ChatSidebar
/// type: widget
/// depends_on:
///   - ChatSessionNotifier
///   - ChatSession
/// owns: []
/// @end
class ChatSidebar extends ConsumerStatefulWidget {
  /// The feature key to filter sessions by (e.g. 'career_path', 'job_hunter').
  final String feature;

  /// Called when the user selects a session from the sidebar.
  final void Function(String sessionId) onSessionSelected;

  /// Called when the user requests to create a new session.
  final VoidCallback onNewSession;

  /// Called when the user forks the active session.
  final VoidCallback? onFork;

  const ChatSidebar({
    super.key,
    required this.feature,
    required this.onSessionSelected,
    required this.onNewSession,
    this.onFork,
  });

  @override
  ConsumerState<ChatSidebar> createState() => _ChatSidebarState();
}

class _ChatSidebarState extends ConsumerState<ChatSidebar>
    with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  String? _previewSessionId;
  late final AnimationController _slideController;
  late final Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _slideAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    if (_isOpen) {
      _slideController.forward();
      // Load sessions for this feature when sidebar opens
      ref.read(chatSessionNotifierProvider.notifier).loadSessions(feature: widget.feature);
    } else {
      _slideController.reverse();
      _clearPreview();
    }
  }

  void _clearPreview() {
    if (_previewSessionId != null) {
      setState(() => _previewSessionId = null);
    }
  }

  void _startPreview(String sessionId) {
    HapticFeedback.mediumImpact();
    setState(() => _previewSessionId = sessionId);
  }

  IconData _iconForSession(ChatSession session) {
    switch (session.iconName) {
      case 'route':
        return Icons.route_rounded;
      case 'radar':
        return Icons.radar_rounded;
      case 'hub':
        return Icons.hub_rounded;
      case 'fork':
        return Icons.call_split_rounded;
      default:
        return Icons.chat_bubble_outline_rounded;
    }
  }

  Color _accentForFeature() {
    switch (widget.feature) {
      case 'career_path':
        return const Color(0xFF22C55E);
      case 'job_hunter':
        return const Color(0xFF3B82F6);
      case 'deep_research':
        return const Color(0xFFA855F7);
      default:
        return const Color(0xFF22C55E);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatSessionNotifierProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final featureAccent = _accentForFeature();
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);
    final bgColor = isDark ? const Color(0xFF0D0D0D) : Colors.white;

    final featureSessions = chatState.sessions
        .where((s) => s.feature == widget.feature && !s.isArchived)
        .toList();

    // Find the session being previewed
    ChatSession? previewSession;
    if (_previewSessionId != null) {
      try {
        previewSession = featureSessions.firstWhere((s) => s.id == _previewSessionId);
      } catch (_) {}
    }

    return Stack(
      children: [
        // Glitch/Blur Overlay when previewing
        if (_previewSessionId != null)
          Positioned.fill(
            child: GestureDetector(
              onTap: _clearPreview,
              child: AnimatedOpacity(
                opacity: _previewSessionId != null ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    color: (isDark ? Colors.black : Colors.white).withAlpha(100),
                    child: _buildPreviewTooltip(previewSession, theme, featureAccent),
                  ),
                ),
              ),
            ),
          ),

        // Toggle button (always visible, top-left)
        Positioned(
          top: 0,
          left: 0,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _toggle,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    _isOpen ? Icons.close_rounded : Icons.menu_rounded,
                    key: ValueKey(_isOpen),
                    size: 20,
                    color: theme.fgMuted,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Slim sidebar panel
        AnimatedBuilder(
          animation: _slideAnimation,
          builder: (context, child) {
            final slideOffset = -1.0 + _slideAnimation.value;
            return Positioned(
              top: 44,
              left: 0,
              bottom: 0,
              child: FractionalTranslation(
                translation: Offset(slideOffset, 0),
                child: child,
              ),
            );
          },
          child: Container(
            width: 56,
            decoration: BoxDecoration(
              color: bgColor,
              border: Border(
                right: BorderSide(color: borderColor, width: 1),
              ),
            ),
            child: Column(
              children: [
                // New session button
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: IconButton(
                    onPressed: widget.onNewSession,
                    icon: Icon(Icons.add_rounded, color: featureAccent, size: 20),
                    tooltip: 'New Session',
                    style: IconButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, color: borderColor),

                // Session icons list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: featureSessions.length,
                    itemBuilder: (context, index) {
                      final session = featureSessions[index];
                      final isActive = session.id == chatState.activeSessionId;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: GestureDetector(
                          onTap: () {
                            widget.onSessionSelected(session.id);
                            _toggle();
                          },
                          onLongPress: () => _startPreview(session.id),
                          onLongPressEnd: (_) => _clearPreview(),
                          child: Container(
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? featureAccent.withAlpha(25)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isActive
                                  ? Border.all(color: featureAccent.withAlpha(100), width: 1.5)
                                  : null,
                            ),
                            child: Center(
                              child: Icon(
                                _iconForSession(session),
                                size: 18,
                                color: isActive ? featureAccent : theme.fgSubtle,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Fork button at bottom
                if (widget.onFork != null) ...[
                  Divider(height: 1, color: borderColor),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: IconButton(
                      onPressed: widget.onFork,
                      icon: Icon(Icons.call_split_rounded, color: theme.fgSubtle, size: 18),
                      tooltip: 'Fork Session 🔀',
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewTooltip(
    ChatSession? session,
    ThemeData theme,
    Color accent,
  ) {
    if (session == null) return const SizedBox.shrink();

    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withAlpha(80), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accent.withAlpha(20),
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconForSession(session), size: 18, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    session.title,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PreviewInfoRow(
              label: 'VERSION',
              value: 'v${session.currentVersion}',
            ),
            const SizedBox(height: 6),
            _PreviewInfoRow(
              label: 'MESSAGES',
              value: '${session.messages.length}',
            ),
            const SizedBox(height: 6),
            _PreviewInfoRow(
              label: 'UPDATED',
              value: _formatDate(session.updatedAt),
            ),
            if (session.parentSessionId != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.call_split_rounded, size: 12, color: theme.fgSubtle),
                  const SizedBox(width: 6),
                  Text(
                    'Forked',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: theme.fgSubtle,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ).animate().fadeIn(duration: 150.ms).scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1.0, 1.0),
            duration: 150.ms,
          ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _PreviewInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 9,
            color: theme.fgSubtle,
            letterSpacing: 1,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            color: theme.fgMuted,
          ),
        ),
      ],
    );
  }
}
