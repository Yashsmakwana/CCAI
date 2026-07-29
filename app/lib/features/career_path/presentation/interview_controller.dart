import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:careercraft/features/chat_history/domain/entities/chat_session.dart';
import 'package:careercraft/features/chat_history/domain/entities/path_version.dart';
import '../../../core/di/injection.dart';
import '../application/generate_roadmap_use_case.dart';
import '../domain/entities/career_dna.dart';
import '../data/repositories/ai_coach_repository.dart';
import '../data/local/isar_storage_repository.dart';
import '../domain/services/interview_completion_policy.dart';
import '../../../../core/ai/data/ai_provider_client.dart';
import '../domain/entities/research_policy.dart';

/// @repograph
/// version: 1
/// node: InterviewController
/// type: state_notifier
/// depends_on:
///   - AICoachRepository
///   - IsarStorageRepository
///   - GenerateRoadmapUseCase
///   - InterviewCompletionPolicy
/// owns:
///   - InterviewState
/// @end

enum InterviewStatus {
  interviewing,
  requiresCriticalDetails,
  generationAvailable,
  generating,
  roadmapReady,
}

/// @repograph
/// version: 1
/// node: InterviewState
/// type: state
/// depends_on:
///   - CareerDNA
/// owns: []
/// @end
class InterviewState {
  final CareerDNA dna;
  final List<Map<String, String>> chatHistory;
  final bool isLoading;
  final String? error;
  final InterviewStatus status;
  final ResearchPolicy researchPolicy;

  InterviewState({
    required this.dna,
    this.chatHistory = const [],
    this.isLoading = false,
    this.error,
    this.status = InterviewStatus.interviewing,
    this.researchPolicy = ResearchPolicy.direct,
  });

  InterviewState copyWith({
    CareerDNA? dna,
    List<Map<String, String>>? chatHistory,
    bool? isLoading,
    String? error,
    bool clearError = false,
    InterviewStatus? status,
    ResearchPolicy? researchPolicy,
  }) {
    return InterviewState(
      dna: dna ?? this.dna,
      chatHistory: chatHistory ?? this.chatHistory,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      status: status ?? this.status,
      researchPolicy: researchPolicy ?? this.researchPolicy,
    );
  }
}

class InterviewController extends StateNotifier<InterviewState> {
  String sessionId;
  final AICoachRepository _aiCoachRepo;
  final IsarStorageRepository _storageRepo;
  final GenerateRoadmapUseCase _generateRoadmap;
  final InterviewCompletionPolicy _policy = InterviewCompletionPolicy();

  InterviewController(
    this._aiCoachRepo,
    this._storageRepo,
    this._generateRoadmap, {
    this.sessionId = 'default_career_path',
  }) : super(InterviewState(dna: CareerDNA())) {
    _init();
  }

  /// Switch to a different session, re-loading its chat history and state.
  Future<void> loadSession(String newSessionId) async {
    sessionId = newSessionId;
    await _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final savedDna = await _storageRepo.getCareerDNAForSession(sessionId);
      final chatSession = await _storageRepo.getChatSession(sessionId);
      final legacyChatState = await _storageRepo.getChatState();

      final List<Map<String, String>> history;
      if (chatSession != null && chatSession.messages.isNotEmpty) {
        history = chatSession.messages;
      } else if (sessionId == 'default_career_path') {
        history = (legacyChatState['history'] as List?)
                ?.whereType<Map>()
                .map((message) => Map<String, String>.from(message))
                .toList() ??
            [];
      } else {
        history = [];
      }

      var status = InterviewStatus.interviewing;
      if (chatSession == null && sessionId == 'default_career_path' && legacyChatState['status'] != null) {
        status = InterviewStatus.values.firstWhere(
          (value) => value.name == legacyChatState['status'],
          orElse: () => InterviewStatus.interviewing,
        );
      }

      final roadmap = await _storageRepo.getRoadmapForSession(sessionId);
      if (roadmap != null) {
        status = InterviewStatus.roadmapReady;
      }

      if (!mounted) return;

      state = state.copyWith(
        dna: savedDna ?? CareerDNA(),
        chatHistory: history,
        status: savedDna == null ? InterviewStatus.interviewing : status,
      );

      if (status == InterviewStatus.interviewing &&
          history.isNotEmpty &&
          history.last['role'] == 'user') {
        await _evaluate();
      }
    } catch (error) {
      if (mounted) {
        state = state.copyWith(error: error.toString());
      }
    } finally {
      if (mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  Future<void> _persistSessionData(List<Map<String, String>> history, InterviewStatus status) async {
    final existingSession = await _storageRepo.getChatSession(sessionId);
    final now = DateTime.now();
    final updatedSession = (existingSession ??
            ChatSession(
              id: sessionId,
              feature: 'career_path',
              title: state.dna.targetRole.isNotEmpty ? state.dna.targetRole : 'Career Path Chat',
              createdAt: now,
              updatedAt: now,
            ))
        .copyWith(
      messages: history,
      updatedAt: now,
      title: state.dna.targetRole.isNotEmpty ? state.dna.targetRole : null,
    );

    await _storageRepo.saveChatSession(updatedSession);
    await _storageRepo.saveChatState(history, status.name);
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty ||
        state.isLoading ||
        state.status != InterviewStatus.interviewing) {
      return;
    }

    final history = [...state.chatHistory, {'role': 'user', 'content': message.trim()}];
    state = state.copyWith(
      chatHistory: history,
      isLoading: true,
      clearError: true,
    );
    try {
      await _persistSessionData(history, InterviewStatus.interviewing);
      await _evaluate();
    } catch (error) {
      if (mounted) {
        state = state.copyWith(error: error.toString(), isLoading: false);
      }
    }
  }

  Future<void> _evaluate() async {
    final result = await _aiCoachRepo.evaluateInterviewState(
      currentDna: state.dna,
      chatHistory: state.chatHistory,
    );
    final questionCount = state.chatHistory.where((message) => message['role'] == 'user').length;
    final decision = _policy.evaluate(
      dna: result.updatedCareerDNA,
      questionCount: questionCount,
      aiSufficientFlag: result.sufficientForRoadmap,
    );
    final status = switch (decision) {
      InterviewDecision.offerGeneration => InterviewStatus.generationAvailable,
      InterviewDecision.requireCriticalDetails => InterviewStatus.requiresCriticalDetails,
      InterviewDecision.continueInterview => InterviewStatus.interviewing,
    };
    final assistantMessage = decision == InterviewDecision.requireCriticalDetails
        ? 'Before I generate your path, add your target role, current proficiency, and at least one skill below.'
        : '${result.assistantResponse}${result.nextQuestion.isNotEmpty ? '\n\n${result.nextQuestion}' : ''}';
    final dna = result.updatedCareerDNA.copyWith(
      isComplete: status == InterviewStatus.generationAvailable,
    );
    final history = [...state.chatHistory, {'role': 'assistant', 'content': assistantMessage}];

    await _storageRepo.saveCareerDNAForSession(sessionId, dna);
    await _storageRepo.saveCareerDNA(dna);
    await _persistSessionData(history, status);

    if (!mounted) return;
    state = state.copyWith(
      dna: dna,
      chatHistory: history,
      isLoading: false,
      status: status,
    );
  }

  Future<void> provideCriticalDetails({
    required String targetRole,
    required String currentProficiency,
    required String skills,
  }) async {
    final skillList = skills.split(',').map((skill) => skill.trim()).where((skill) => skill.isNotEmpty).toList();
    if (targetRole.trim().isEmpty || currentProficiency.trim().isEmpty || skillList.isEmpty) {
      state = state.copyWith(error: 'Target role, proficiency, and at least one skill are required.');
      return;
    }

    final dna = state.dna.copyWith(
      targetRole: targetRole.trim(),
      currentProficiency: currentProficiency.trim(),
      backgroundSkills: skillList,
      isComplete: true,
    );
    final history = [
      ...state.chatHistory,
      {'role': 'user', 'content': 'Target role: ${dna.targetRole}\nProficiency: ${dna.currentProficiency}\nSkills: ${dna.backgroundSkills.join(', ')}'},
      {'role': 'assistant', 'content': 'Thanks. I have the essentials to build your first personalized path.'},
    ];
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _storageRepo.saveCareerDNAForSession(sessionId, dna);
      await _storageRepo.saveCareerDNA(dna);
      await _persistSessionData(history, InterviewStatus.generationAvailable);
      state = state.copyWith(
        dna: dna,
        chatHistory: history,
        isLoading: false,
        status: InterviewStatus.generationAvailable,
      );
    } catch (error) {
      state = state.copyWith(error: error.toString(), isLoading: false);
    }
  }

  Future<void> personalizeFurther() async {
    if (state.status != InterviewStatus.generationAvailable || state.isLoading) return;
    state = state.copyWith(status: InterviewStatus.interviewing, clearError: true);
    try {
      await _persistSessionData(state.chatHistory, InterviewStatus.interviewing);
    } catch (error) {
      state = state.copyWith(error: error.toString(), status: InterviewStatus.generationAvailable);
    }
  }

  void selectResearchPolicy(ResearchPolicy policy) {
    state = state.copyWith(researchPolicy: policy);
  }

  Future<void> generateRoadmap() async {
    if (state.status != InterviewStatus.generationAvailable || state.isLoading) return;
    state = state.copyWith(
      status: InterviewStatus.generating,
      isLoading: true,
      clearError: true,
    );
    try {
      final roadmap = await _generateRoadmap.execute(state.dna, state.researchPolicy.type.name);
      
      // Save roadmap and track version history
      await _storageRepo.saveRoadmapForSession(sessionId, roadmap);

      final existingSession = await _storageRepo.getChatSession(sessionId);
      final existingVersions = await _storageRepo.getPathVersions(sessionId);
      final isUpdate = existingVersions.isNotEmpty;
      final newVersionNumber = isUpdate ? (existingSession?.currentVersion ?? 1) + 1 : 1;

      final versionRecord = PathVersion(
        id: 'ver_${DateTime.now().millisecondsSinceEpoch}',
        sessionId: sessionId,
        versionNumber: newVersionNumber,
        roadmapJson: jsonEncode({'title': roadmap.title, 'summary': roadmap.summary}),
        changeSummary: isUpdate
            ? 'Refined path with ${state.researchPolicy.name} policy'
            : 'Initial career path created',
        createdAt: DateTime.now(),
      );

      await _storageRepo.savePathVersion(versionRecord);

      if (existingSession != null && isUpdate) {
        await _storageRepo.saveChatSession(
          existingSession.copyWith(
            currentVersion: newVersionNumber,
            updatedAt: DateTime.now(),
          ),
        );
      }

      state = state.copyWith(
        status: InterviewStatus.roadmapReady,
        isLoading: false,
      );
    } catch (error) {
      String displayError = 'We encountered an error generating your career roadmap. Please try again.';
      if (error is AIFailure) {
        if (error.type == AIFailureType.nonRetryable) {
          displayError = 'AI configuration or credential error: ${error.message}';
        } else if (error.type == AIFailureType.transient) {
          displayError = 'AI Service is temporarily unavailable. Please try again.';
        } else if (error.type == AIFailureType.validation) {
          displayError = 'Unable to parse AI response. Please try again.';
        }
      }
      state = state.copyWith(
        status: InterviewStatus.generationAvailable,
        isLoading: false,
        error: displayError,
      );
    }
  }
}

final interviewControllerFamilyProvider = StateNotifierProvider.autoDispose
    .family<InterviewController, InterviewState, String>((ref, sessionId) {
  return InterviewController(
    ref.watch(aiCoachRepositoryProvider),
    ref.watch(storageRepositoryProvider),
    ref.watch(generateRoadmapUseCaseProvider),
    sessionId: sessionId,
  );
});

final interviewControllerProvider = StateNotifierProvider.autoDispose<InterviewController, InterviewState>((ref) {
  return InterviewController(
    ref.watch(aiCoachRepositoryProvider),
    ref.watch(storageRepositoryProvider),
    ref.watch(generateRoadmapUseCaseProvider),
    sessionId: 'default_career_path',
  );
});
