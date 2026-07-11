import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/di/injection.dart';
import '../domain/entities/career_dna.dart';
import '../domain/repositories/ai_coach_repository.dart';
import '../domain/repositories/storage_repository.dart';

class InterviewState {
  final CareerDNA dna;
  final List<Map<String, String>> chatHistory;
  final bool isLoading;
  final String? error;
  final bool isReadyForRoadmap;

  InterviewState({
    required this.dna,
    this.chatHistory = const [],
    this.isLoading = false,
    this.error,
    this.isReadyForRoadmap = false,
  });

  InterviewState copyWith({
    CareerDNA? dna,
    List<Map<String, String>>? chatHistory,
    bool? isLoading,
    String? error,
    bool clearError = false,
    bool? isReadyForRoadmap,
  }) {
    return InterviewState(
      dna: dna ?? this.dna,
      chatHistory: chatHistory ?? this.chatHistory,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isReadyForRoadmap: isReadyForRoadmap ?? this.isReadyForRoadmap,
    );
  }
}

class InterviewController extends StateNotifier<InterviewState> {
  final AICoachRepository _aiCoachRepo;
  final StorageRepository _storageRepo;

  InterviewController(this._aiCoachRepo, this._storageRepo)
      : super(InterviewState(dna: CareerDNA())) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true);
    try {
      final savedDna = await _storageRepo.getCareerDNA();
      if (savedDna != null) {
        state = state.copyWith(dna: savedDna);
      } else {
        // Initial welcome evaluation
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

    state = state.copyWith(chatHistory: newHistory, isLoading: true, clearError: true);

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
        'content': result.assistantResponse +
            (result.nextQuestion.isNotEmpty ? '\n\n' + result.nextQuestion : '')
      });

    await _storageRepo.saveCareerDNA(result.updatedCareerDNA);

    state = state.copyWith(
      dna: result.updatedCareerDNA,
      chatHistory: updatedHistory,
      isLoading: false,
      isReadyForRoadmap: result.sufficientForRoadmap,
    );
  }
}

final interviewControllerProvider = StateNotifierProvider.autoDispose<InterviewController, InterviewState>((ref) {
  return InterviewController(getIt<AICoachRepository>(), getIt<StorageRepository>());
});
