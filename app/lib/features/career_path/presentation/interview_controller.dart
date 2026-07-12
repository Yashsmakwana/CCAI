import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection.dart';
import '../domain/entities/career_dna.dart';
import '../domain/repositories/ai_coach_repository.dart';
import '../domain/repositories/storage_repository.dart';

import '../domain/services/interview_completion_policy.dart';

enum InterviewStatus {
  interviewing,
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

  InterviewState({
    required this.dna,
    this.chatHistory = const [],
    this.isLoading = false,
    this.error,
    this.status = InterviewStatus.interviewing,
  });

  InterviewState copyWith({
    CareerDNA? dna,
    List<Map<String, String>>? chatHistory,
    bool? isLoading,
    String? error,
    bool clearError = false,
    InterviewStatus? status,
  }) {
    return InterviewState(
      dna: dna ?? this.dna,
      chatHistory: chatHistory ?? this.chatHistory,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      status: status ?? this.status,
    );
  }
}

class InterviewController extends StateNotifier<InterviewState> {
  final AICoachRepository _aiCoachRepo;
  final StorageRepository _storageRepo;
  final InterviewCompletionPolicy _policy = InterviewCompletionPolicy();

  InterviewController(this._aiCoachRepo, this._storageRepo)
      : super(InterviewState(dna: CareerDNA())) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    try {
      final savedDna = await _storageRepo.getCareerDNA();
      final chatData = await _storageRepo.getChatState();
      
      final history = (chatData['history'] as List).cast<Map<String, String>>();
      final statusStr = chatData['status'] as String;

      final restoredStatus = InterviewStatus.values.firstWhere(
        (e) => e.name == statusStr, 
        orElse: () => InterviewStatus.interviewing,
      );

      if (savedDna != null) {
        state = state.copyWith(
          dna: savedDna, 
          chatHistory: history,
          status: restoredStatus,
        );
        if (history.isEmpty) {
           await _evaluate();
        }
      } else {
        await _evaluate();
      }
    } catch (e) {
      state = state.copyWith(error: e.toString());
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    final newHistory = List<Map<String, String>>.from(state.chatHistory)
      ..add({'role': 'user', 'content': message});

    state = state.copyWith(chatHistory: newHistory, isLoading: true, clearError: true, status: InterviewStatus.interviewing);

    try {
      await _evaluate();
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> _evaluate() async {
    final result = await _aiCoachRepo.evaluateInterviewState(
      currentDna: state.dna,
      chatHistory: state.chatHistory,
    );

    final updatedHistory = List<Map<String, String>>.from(state.chatHistory)
      ..add({
        'role': 'assistant',
        'content': '${result.assistantResponse}${result.nextQuestion.isNotEmpty ? '\n\n${result.nextQuestion}' : ''}'
      });

    final questionCount = updatedHistory.where((m) => m['role'] == 'user').length;
    
    final decision = _policy.evaluate(
      dna: result.updatedCareerDNA,
      questionCount: questionCount,
      aiSufficientFlag: result.sufficientForRoadmap,
    );

    final newStatus = decision == InterviewDecision.offerGeneration 
      ? InterviewStatus.generationAvailable 
      : InterviewStatus.interviewing;

    await _storageRepo.saveCareerDNA(result.updatedCareerDNA);
    await _storageRepo.saveChatState(updatedHistory, newStatus.name);

    state = state.copyWith(
      dna: result.updatedCareerDNA,
      chatHistory: updatedHistory,
      isLoading: false,
      status: newStatus,
    );
  }

  void personalizeFurther() {
    state = state.copyWith(status: InterviewStatus.interviewing);
  }

  Future<void> generateRoadmap() async {
    state = state.copyWith(status: InterviewStatus.generating);
    // Boundary for Day 3
  }
}

final interviewControllerProvider = StateNotifierProvider.autoDispose<InterviewController, InterviewState>((ref) {
  return InterviewController(getIt<AICoachRepository>(), getIt<StorageRepository>());
});
