import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/core/di/injection.dart';
import '../../domain/entities/skill_session.dart';
import '../../domain/entities/node_state.dart';
import '../../domain/repositories/i_skill_storage_repository.dart';
import '../../data/repositories/skill_isar_storage_repository.dart';
import '../../application/generate_skill_roadmap_use_case.dart';

/// Immutable state for [SkillRoadmapNotifier].
class SkillBuilderState {
  final List<SkillSession> sessions;
  final SkillSession? activeSession;
  final bool isLoading;
  final bool isGenerating;
  final String? error;

  const SkillBuilderState({
    this.sessions = const [],
    this.activeSession,
    this.isLoading = false,
    this.isGenerating = false,
    this.error,
  });

  SkillBuilderState copyWith({
    List<SkillSession>? sessions,
    SkillSession? activeSession,
    bool clearActiveSession = false,
    bool? isLoading,
    bool? isGenerating,
    String? error,
    bool clearError = false,
  }) {
    return SkillBuilderState(
      sessions: sessions ?? this.sessions,
      activeSession: clearActiveSession ? null : (activeSession ?? this.activeSession),
      isLoading: isLoading ?? this.isLoading,
      isGenerating: isGenerating ?? this.isGenerating,
      error: clearError ? null : (error ?? this.error),
    );
  }

  bool get hasActiveRoadmap => activeSession?.roadmap != null;
}

/// Riverpod [StateNotifier] managing all Skill Builder session and roadmap state.
class SkillRoadmapNotifier extends StateNotifier<SkillBuilderState> {
  final ISkillStorageRepository _storageRepo;
  final GenerateSkillRoadmapUseCase _generateUseCase;

  SkillRoadmapNotifier(this._storageRepo, this._generateUseCase)
      : super(const SkillBuilderState()) {
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final sessions = await _storageRepo.getSessions();
      if (!mounted) return;
      state = state.copyWith(
        sessions: sessions,
        activeSession: sessions.isNotEmpty ? sessions.first : null,
        isLoading: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> reload() => _loadSessions();

  /// Creates and persists a new [SkillSession].
  ///
  /// Returns `false` and exposes the failure through [SkillBuilderState.error]
  /// when persistence fails.
  Future<bool> createSession({
    required String targetSkill,
    required String targetRole,
    required int weeklyHourBudget,
    required String experienceLevel,
    required bool webSearchEnabled,
  }) async {
    final now = DateTime.now();
    final session = SkillSession(
      id: 'skill_${now.microsecondsSinceEpoch}_${Random().nextInt(9999)}',
      title: targetSkill,
      targetRole: targetRole,
      weeklyHourBudget: weeklyHourBudget,
      experienceLevel: experienceLevel,
      webSearchEnabled: webSearchEnabled,
      createdAt: now,
      updatedAt: now,
    );

    try {
      await _storageRepo.saveSession(session);
      if (!mounted) return false;
      state = state.copyWith(
        sessions: [session, ...state.sessions],
        activeSession: session,
        clearError: true,
      );
      return true;
    } catch (error) {
      if (mounted) {
        state = state.copyWith(error: error.toString());
      }
      return false;
    }
  }

  /// Generates a [SkillRoadmap] for the [activeSession].
  Future<void> generateRoadmap() async {
    final session = state.activeSession;
    if (session == null) return;

    state = state.copyWith(isGenerating: true, clearError: true);
    try {
      final updatedSession = await _generateUseCase.execute(session);
      if (!mounted) return;

      final updatedSessions = state.sessions.map((s) {
        return s.id == updatedSession.id ? updatedSession : s;
      }).toList();

      state = state.copyWith(
        sessions: updatedSessions,
        activeSession: updatedSession,
        isGenerating: false,
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        error: e.toString(),
        isGenerating: false,
      );
    }
  }

  /// Generates a [SkillRoadmap] for a specific [sessionId].
  Future<void> generateRoadmapForSession(String sessionId) async {
    final session = _findLoadedSession(sessionId);
    if (session == null) {
      state = state.copyWith(error: 'Skill session not found.');
      return;
    }

    state = state.copyWith(isGenerating: true, clearError: true);
    try {
      final updatedSession = await _generateUseCase.execute(session);
      if (!mounted) return;

      final updatedSessions = state.sessions.map((current) {
        return current.id == updatedSession.id ? updatedSession : current;
      }).toList();

      state = state.copyWith(
        sessions: updatedSessions,
        activeSession: updatedSession,
        isGenerating: false,
      );
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(error: error.toString(), isGenerating: false);
    }
  }

  /// Sets [sessionId] as the active session, retrieving it when not loaded.
  Future<void> selectSession(String sessionId) async {
    final loadedSession = _findLoadedSession(sessionId);
    if (loadedSession != null) {
      state = state.copyWith(activeSession: loadedSession, clearError: true);
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = await _storageRepo.getSession(sessionId);
      if (!mounted) return;
      if (session == null) {
        state = state.copyWith(error: 'Skill session not found.', isLoading: false);
        return;
      }
      state = state.copyWith(
        sessions: [session, ...state.sessions],
        activeSession: session,
        isLoading: false,
      );
    } catch (error) {
      if (!mounted) return;
      state = state.copyWith(error: error.toString(), isLoading: false);
    }
  }

  /// Updates the [NodeState] for [nodeId] in the active session's roadmap.
  Future<void> updateNodeState(String nodeId, NodeState newState) async {
    final session = state.activeSession;
    if (session?.roadmap == null) return;

    final updatedRoadmap = session!.roadmap!.copyWithNodeState(nodeId, newState);
    final updatedSession = session.copyWith(roadmap: updatedRoadmap, updatedAt: DateTime.now());

    await _storageRepo.saveSession(updatedSession);
    if (!mounted) return;

    final updatedSessions = state.sessions.map((s) {
      return s.id == updatedSession.id ? updatedSession : s;
    }).toList();

    state = state.copyWith(sessions: updatedSessions, activeSession: updatedSession);
  }

  Future<void> deleteSession(String sessionId) async {
    await _storageRepo.deleteSession(sessionId);
    if (!mounted) return;

    final updatedSessions = state.sessions.where((s) => s.id != sessionId).toList();
    final nextActive = updatedSessions.isNotEmpty ? updatedSessions.first : null;
    state = state.copyWith(
      sessions: updatedSessions,
      activeSession: nextActive,
      clearActiveSession: nextActive == null,
    );
  }

  SkillSession? _findLoadedSession(String sessionId) {
    for (final session in state.sessions) {
      if (session.id == sessionId) return session;
    }
    return null;
  }

  void clearError() => state = state.copyWith(clearError: true);
}

// ---------------------------------------------------------------------------
// Riverpod Providers
// ---------------------------------------------------------------------------

final skillStorageRepositoryProvider =
    Provider<SkillIsarStorageRepository>((ref) => getIt<SkillIsarStorageRepository>());

final generateSkillRoadmapUseCaseProvider =
    Provider<GenerateSkillRoadmapUseCase>((ref) => getIt<GenerateSkillRoadmapUseCase>());

final skillRoadmapNotifierProvider =
    StateNotifierProvider<SkillRoadmapNotifier, SkillBuilderState>((ref) {
  return SkillRoadmapNotifier(
    ref.watch(skillStorageRepositoryProvider),
    ref.watch(generateSkillRoadmapUseCaseProvider),
  );
});
