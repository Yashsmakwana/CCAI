import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:careercraft/core/theme/app_theme.dart';
import 'package:careercraft/core/di/injection.dart';
import 'package:careercraft/features/chat_history/domain/entities/chat_session.dart';
import 'package:careercraft/features/chat_history/domain/entities/path_version.dart';
import 'package:careercraft/features/career_path/data/local/isar_storage_repository.dart';

/// @repograph
/// version: 1
/// node: VersionArchiveScreen
/// type: widget
/// depends_on:
///   - IsarStorageRepository
///   - PathVersion
///   - ChatSession
/// owns: []
/// @end
class VersionArchiveScreen extends ConsumerStatefulWidget {
  /// If non-null, shows archive for this specific session only.
  /// If null, shows the global archive across all sessions.
  final String? sessionId;

  const VersionArchiveScreen({super.key, this.sessionId});

  @override
  ConsumerState<VersionArchiveScreen> createState() => _VersionArchiveScreenState();
}

class _VersionArchiveScreenState extends ConsumerState<VersionArchiveScreen> {
  List<ChatSession> _sessions = [];
  Map<String, List<PathVersion>> _versionsBySession = {};
  bool _isLoading = true;
  String? _expandedSessionId;

  @override
  void initState() {
    super.initState();
    _loadArchiveData();
  }

  Future<void> _loadArchiveData() async {
    setState(() => _isLoading = true);
    final storageRepo = getIt<IsarStorageRepository>();

    if (widget.sessionId != null) {
      // Single session archive
      final session = await storageRepo.getChatSession(widget.sessionId!);
      final versions = await storageRepo.getPathVersions(widget.sessionId!);
      setState(() {
        _sessions = session != null ? [session] : [];
        _versionsBySession = {widget.sessionId!: versions};
        _expandedSessionId = widget.sessionId;
        _isLoading = false;
      });
    } else {
      // Global archive — load all sessions with versions
      final allSessions = await storageRepo.getChatSessions(includeArchived: true);
      final versionsMap = <String, List<PathVersion>>{};
      for (final session in allSessions) {
        final versions = await storageRepo.getPathVersions(session.id);
        if (versions.isNotEmpty) {
          versionsMap[session.id] = versions;
        }
      }
      setState(() {
        _sessions = allSessions;
        _versionsBySession = versionsMap;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.accent;
    final fgMuted = theme.fgMuted;
    final fgSubtle = theme.fgSubtle;
    final borderColor = isDark ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB);

    final isGlobal = widget.sessionId == null;
    final title = isGlobal ? 'Global Archive' : 'Version History';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Row(
          children: [
            Icon(
              isGlobal ? Icons.inventory_2_outlined : Icons.history_rounded,
              size: 16,
              color: fgSubtle,
            ),
            const SizedBox(width: 8),
            Text(title),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 48, color: fgSubtle),
                      const SizedBox(height: 16),
                      Text(
                        'No versions yet',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 14,
                          color: fgMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Versions are created when you personalize a path.',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          color: fgSubtle,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _sessions.length,
                  itemBuilder: (context, index) {
                    final session = _sessions[index];
                    final versions = _versionsBySession[session.id] ?? [];
                    final isExpanded = _expandedSessionId == session.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor, width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          // Session Header
                          InkWell(
                            onTap: isGlobal
                                ? () => setState(() {
                                      _expandedSessionId =
                                          isExpanded ? null : session.id;
                                    })
                                : null,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    _featureIcon(session.feature),
                                    size: 18,
                                    color: _featureColor(session.feature),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          session.title,
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'v${session.currentVersion} • ${versions.length} version${versions.length == 1 ? '' : 's'}',
                                          style: GoogleFonts.jetBrainsMono(
                                            fontSize: 10,
                                            color: fgSubtle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (session.isArchived)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: fgSubtle.withAlpha(20),
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'ARCHIVED',
                                        style: GoogleFonts.jetBrainsMono(
                                          fontSize: 8,
                                          color: fgSubtle,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ),
                                  if (isGlobal) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      isExpanded
                                          ? Icons.expand_less_rounded
                                          : Icons.expand_more_rounded,
                                      size: 20,
                                      color: fgSubtle,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),

                          // Version Timeline (expanded)
                          if (isExpanded && versions.isNotEmpty)
                            Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(
                                      color: borderColor, width: 1),
                                ),
                              ),
                              child: Column(
                                children: versions
                                    .reversed
                                    .toList()
                                    .asMap()
                                    .entries
                                    .map((entry) {
                                  final idx = entry.key;
                                  final version = entry.value;
                                  final isLatest = idx == 0;

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Timeline dot + line
                                        Column(
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: isLatest
                                                    ? accent
                                                    : fgSubtle.withAlpha(80),
                                                border: isLatest
                                                    ? Border.all(
                                                        color: accent
                                                            .withAlpha(60),
                                                        width: 2)
                                                    : null,
                                              ),
                                            ),
                                            if (idx < versions.length - 1)
                                              Container(
                                                width: 1,
                                                height: 32,
                                                color:
                                                    borderColor,
                                              ),
                                          ],
                                        ),
                                        const SizedBox(width: 12),
                                        // Version info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    'v${version.versionNumber}',
                                                    style: GoogleFonts
                                                        .jetBrainsMono(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isLatest
                                                          ? accent
                                                          : fgMuted,
                                                    ),
                                                  ),
                                                  if (isLatest) ...[
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              horizontal: 4,
                                                              vertical: 1),
                                                      decoration:
                                                          BoxDecoration(
                                                        color: accent
                                                            .withAlpha(20),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    3),
                                                      ),
                                                      child: Text(
                                                        'LATEST',
                                                        style: GoogleFonts
                                                            .jetBrainsMono(
                                                          fontSize: 8,
                                                          color: accent,
                                                          fontWeight:
                                                              FontWeight
                                                                  .bold,
                                                          letterSpacing: 1,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                  const Spacer(),
                                                  Text(
                                                    _formatDate(
                                                        version.createdAt),
                                                    style: GoogleFonts
                                                        .jetBrainsMono(
                                                      fontSize: 9,
                                                      color: fgSubtle,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (version.changeSummary
                                                  .isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Text(
                                                  version.changeSummary,
                                                  style: GoogleFonts
                                                      .jetBrainsMono(
                                                    fontSize: 10,
                                                    color: fgMuted,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ).animate().fadeIn(
                                        delay: Duration(
                                            milliseconds: idx * 80),
                                        duration: 300.ms,
                                      );
                                }).toList(),
                              ),
                            ),
                        ],
                      ),
                    ).animate().fadeIn(
                          delay: Duration(milliseconds: index * 100),
                          duration: 400.ms,
                        );
                  },
                ),
    );
  }

  IconData _featureIcon(String feature) {
    switch (feature) {
      case 'career_path':
        return Icons.route_rounded;
      case 'job_hunter':
        return Icons.radar_rounded;
      case 'deep_research':
        return Icons.hub_rounded;
      default:
        return Icons.chat_bubble_outline_rounded;
    }
  }

  Color _featureColor(String feature) {
    switch (feature) {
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

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                     'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
