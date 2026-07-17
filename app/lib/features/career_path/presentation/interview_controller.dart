import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection.dart';
import '../application/generate_roadmap_use_case.dart';
import '../domain/entities/career_dna.dart';
import '../domain/repositories/ai_coach_repository.dart';
import '../domain/repositories/storage_repository.dart';
import '../domain/services/interview_completion_policy.dart';
import '../../../../core/ai/domain/ai_provider_client.dart';
import '../domain/entities/research_policy.dart';

enum InterviewStatus {
  interviewing,
  requiresCriticalDetails,
  generationAvailable,
  generating,
  roadmapReady,
}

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
  final AICoachRepository _aiCoachRepo;
  final StorageRepository _storageRepo;
  final GenerateRoadmapUseCase _generateRoadmap;
  final InterviewCompletionPolicy _policy = InterviewCompletionPolicy();

  InterviewController(
    this._aiCoachRepo,
    this._storageRepo,
    this._generateRoadmap,
  ) : super(InterviewState(dna: CareerDNA())) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final savedDna = await _storageRepo.getCareerDNA();
      final chatData = await _storageRepo.getChatState();
      final history = (chatData['history'] as List)
          .whereType<Map>()
          .map((message) => Map<String, String>.from(message))
          .toList();
      var status = InterviewStatus.values.firstWhere(
        (value) => value.name == chatData['status'],
        orElse: () => InterviewStatus.interviewing,
      );

      // Fix: Override status if a roadmap has already been generated
      final roadmap = await _storageRepo.getRoadmap();
      if (roadmap != null) {
        status = InterviewStatus.roadmapReady;
      }

      if (!mounted) return;

      state = state.copyWith(
        dna: savedDna ?? CareerDNA(),
        chatHistory: history,
        status: savedDna == null ? InterviewStatus.interviewing : status,
      );

      // Recover interrupted flow: if history ends with a user message, trigger _evaluate
      if (status == InterviewStatus.interviewing &&
          history.isNotEmpty &&
          history.last['role'] == 'user') {
        await _evaluate();
      } else if (history.isEmpty && status == InterviewStatus.interviewing) {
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
      await _storageRepo.saveChatState(history, InterviewStatus.interviewing.name);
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

    await _storageRepo.saveCareerDNA(dna);
    await _storageRepo.saveChatState(history, status.name);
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
      await _storageRepo.saveCareerDNA(dna);
      await _storageRepo.saveChatState(history, InterviewStatus.generationAvailable.name);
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
      await _storageRepo.saveChatState(state.chatHistory, InterviewStatus.interviewing.name);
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
      await _generateRoadmap.execute(state.dna, state.researchPolicy.type.name);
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

final interviewControllerProvider = StateNotifierProvider.autoDispose<InterviewController, InterviewState>((ref) {
  return InterviewController(
    ref.watch(aiCoachRepositoryProvider),
    ref.watch(storageRepositoryProvider),
    ref.watch(generateRoadmapUseCaseProvider),
  );
});
