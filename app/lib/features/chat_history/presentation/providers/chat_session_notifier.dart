import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/di/injection.dart';
import '../../../career_path/data/local/isar_storage_repository.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/path_version.dart';

/// @repograph
/// version: 1
/// node: ChatSessionNotifier
/// type: state_notifier
/// depends_on:
///   - IsarStorageRepository
///   - ChatSession
/// owns:
///   - ChatSessionState
/// @end
/// @repograph
/// version: 1
/// node: ChatSessionState
/// type: state
/// depends_on:
///   - ChatSession
/// owns: []
/// @end
class ChatSessionState {
  final List<ChatSession> sessions;
  final String? activeSessionId;
  final bool isLoading;
  final String? error;
  final String? selectedFeature;

  const ChatSessionState({
    this.sessions = const [],
    this.activeSessionId,
    this.isLoading = false,
    this.error,
    this.selectedFeature,
  });

  ChatSession? get activeSession {
    if (activeSessionId == null) return null;
    try {
      return sessions.firstWhere((s) => s.id == activeSessionId);
    } catch (_) {
      return null;
    }
  }

  ChatSessionState copyWith({
    List<ChatSession>? sessions,
    String? activeSessionId,
    bool clearActiveSessionId = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? selectedFeature,
  }) {
    return ChatSessionState(
      sessions: sessions ?? this.sessions,
      activeSessionId: clearActiveSessionId ? null : (activeSessionId ?? this.activeSessionId),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      selectedFeature: selectedFeature ?? this.selectedFeature,
    );
  }
}

class ChatSessionNotifier extends StateNotifier<ChatSessionState> {
  final IsarStorageRepository _storageRepo;

  ChatSessionNotifier(this._storageRepo) : super(const ChatSessionState()) {
    loadSessions();
  }

  Future<void> loadSessions({String? feature}) async {
    state = state.copyWith(isLoading: true, clearError: true, selectedFeature: feature);
    try {
      final sessions = await _storageRepo.getChatSessions(feature: feature);
      String? activeId = state.activeSessionId;
      final activeExists = sessions.any((s) => s.id == activeId);
      if (!activeExists) {
        activeId = sessions.firstOrNull?.id;
      }
      state = state.copyWith(
        sessions: sessions,
        activeSessionId: activeId,
        clearActiveSessionId: activeId == null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  void setActiveSession(String sessionId) {
    state = state.copyWith(activeSessionId: sessionId);
  }

  Future<ChatSession> createNewSession({
    required String feature,
    required String title,
    String iconName = 'chat',
  }) async {
    final now = DateTime.now();
    final newSession = ChatSession(
      id: 'session_${now.microsecondsSinceEpoch}_${Random().nextInt(10000)}',
      feature: feature,
      title: title,
      iconName: iconName,
      createdAt: now,
      updatedAt: now,
      messages: const [],
      parentSessionId: null,
      currentVersion: 1,
      isArchived: false,
    );

    await _storageRepo.saveChatSession(newSession);
    final updatedList = [newSession, ...state.sessions];
    state = state.copyWith(sessions: updatedList, activeSessionId: newSession.id);
    return newSession;
  }

  /// Explicit Session Forking (🔀)
  Future<ChatSession?> forkActiveSession() async {
    final activeId = state.activeSessionId;
    if (activeId == null) return null;

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final forked = await _storageRepo.forkSession(activeId);
      final updatedList = [forked, ...state.sessions];
      state = state.copyWith(
        sessions: updatedList,
        activeSessionId: forked.id,
        isLoading: false,
      );
      return forked;
    } catch (e) {
      state = state.copyWith(error: 'Failed to fork session: $e', isLoading: false);
      return null;
    }
  }

  Future<void> updateActiveSessionMessages(List<Map<String, String>> messages) async {
    final active = state.activeSession;
    if (active == null) return;

    final updated = active.copyWith(
      messages: messages,
      updatedAt: DateTime.now(),
    );
    await _storageRepo.saveChatSession(updated);

    final updatedList = state.sessions.map((s) => s.id == updated.id ? updated : s).toList();
    state = state.copyWith(sessions: updatedList);
  }

  Future<void> incrementActiveSessionVersion({
    required String changeSummary,
    required String roadmapJsonSnapshot,
  }) async {
    final active = state.activeSession;
    if (active == null) return;

    final newVersionNum = active.currentVersion + 1;
    final versionSnapshot = PathVersion(
      id: 'ver_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(10000)}',
      sessionId: active.id,
      versionNumber: newVersionNum,
      roadmapJson: roadmapJsonSnapshot,
      changeSummary: changeSummary,
      createdAt: DateTime.now(),
    );

    await _storageRepo.savePathVersion(versionSnapshot);

    final updatedSession = active.copyWith(
      currentVersion: newVersionNum,
      updatedAt: DateTime.now(),
    );
    await _storageRepo.saveChatSession(updatedSession);

    final updatedList = state.sessions.map((s) => s.id == updatedSession.id ? updatedSession : s).toList();
    state = state.copyWith(sessions: updatedList);
  }

  Future<void> toggleArchiveSession(String sessionId) async {
    final session = state.sessions.firstWhere((s) => s.id == sessionId);
    final updated = session.copyWith(isArchived: !session.isArchived, updatedAt: DateTime.now());
    await _storageRepo.saveChatSession(updated);

    await loadSessions(feature: state.selectedFeature);
  }
}

final chatSessionNotifierProvider =
    StateNotifierProvider<ChatSessionNotifier, ChatSessionState>((ref) {
  return ChatSessionNotifier(ref.watch(storageRepositoryProvider));
});
