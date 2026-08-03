import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/features/career_path/data/repositories/tavily_search_provider.dart';
import 'package:careercraft/features/career_path/domain/services/evidence_curator.dart';

/// State model for Deep Research screen
class DeepResearchState {
  final bool isSearching;
  final bool isRateLimited;
  final String? errorMessage;
  final String selectedDepth; // 'standard', 'deep', 'exhaustive'
  final int sessionCreditsSpent;
  final List<Map<String, dynamic>> researchHistory;

  const DeepResearchState({
    this.isSearching = false,
    this.isRateLimited = false,
    this.errorMessage,
    this.selectedDepth = 'standard',
    this.sessionCreditsSpent = 0,
    this.researchHistory = const [],
  });

  DeepResearchState copyWith({
    bool? isSearching,
    bool? isRateLimited,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? selectedDepth,
    int? sessionCreditsSpent,
    List<Map<String, dynamic>>? researchHistory,
  }) {
    return DeepResearchState(
      isSearching: isSearching ?? this.isSearching,
      isRateLimited: isRateLimited ?? this.isRateLimited,
      errorMessage: clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      selectedDepth: selectedDepth ?? this.selectedDepth,
      sessionCreditsSpent: sessionCreditsSpent ?? this.sessionCreditsSpent,
      researchHistory: researchHistory ?? this.researchHistory,
    );
  }
}

/// Riverpod provider for Tavily Search Provider instance
final tavilySearchProviderProvider = Provider<TavilySearchProvider>((ref) {
  final dio = Dio();
  final credStore = SecureCredentialStore();
  return TavilySearchProvider(dio, credStore);
});

/// Riverpod provider for EvidenceCurator
final evidenceCuratorProvider = Provider<EvidenceCurator>((ref) {
  return EvidenceCurator();
});

/// StateNotifier provider for Deep Research screen state
final deepResearchNotifierProvider =
    StateNotifierProvider<DeepResearchNotifier, DeepResearchState>((ref) {
  final searchProvider = ref.watch(tavilySearchProviderProvider);
  final curator = ref.watch(evidenceCuratorProvider);
  return DeepResearchNotifier(searchProvider, curator);
});

class DeepResearchNotifier extends StateNotifier<DeepResearchState> {
  final TavilySearchProvider _searchProvider;
  final EvidenceCurator _curator;

  DeepResearchNotifier(this._searchProvider, this._curator)
      : super(const DeepResearchState());

  void setDepth(String depth) {
    state = state.copyWith(selectedDepth: depth);
  }

  Future<void> runResearch(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    state = state.copyWith(
      isSearching: true,
      isRateLimited: false,
      clearErrorMessage: true,
    );

    // Map UI depth selection to Tavily API depth parameters & query limits
    String searchDepth = 'basic';
    int maxResults = 5;

    if (state.selectedDepth == 'deep') {
      searchDepth = 'advanced';
      maxResults = 7;
    } else if (state.selectedDepth == 'exhaustive') {
      searchDepth = 'advanced';
      maxResults = 10;
    }

    final response = await _searchProvider.searchDetailed(
      cleanQuery,
      limit: maxResults,
      searchDepth: searchDepth,
    );

    if (!response.isSuccess) {
      state = state.copyWith(
        isSearching: false,
        isRateLimited: response.isRateLimited,
        errorMessage: response.errorMessage ?? 'Search query failed.',
      );
      return;
    }

    // Curate evidence snippets
    final packet = _curator.curate(response.results);
    final now = DateTime.now();
    final timestamp = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final domains = packet.items.map((e) => e.sourceDomain).toSet().toList();

    final newResult = <String, dynamic>{
      'query': cleanQuery,
      'depth': state.selectedDepth,
      'searchDepth': searchDepth,
      'creditsUsed': response.creditsUsed,
      'totalCreditsSpent': _searchProvider.totalCreditsSpent,
      'evidenceCount': packet.items.length,
      'domains': domains,
      'evidenceItems': packet.items.map((i) => {
        'title': i.title,
        'domain': i.sourceDomain,
        'content': i.content,
      }).toList(),
      'summary': packet.items.isEmpty
          ? 'No relevant intelligence sources returned for "$cleanQuery".'
          : 'Synthesized multi-source intelligence across ${domains.length} domains (${domains.take(3).join(', ')}${domains.length > 3 ? '...' : ''}). Curated ${packet.items.length} clean evidence items.',
      'timestamp': timestamp,
    };

    final updatedHistory = [newResult, ...state.researchHistory];

    state = state.copyWith(
      isSearching: false,
      isRateLimited: false,
      clearErrorMessage: true,
      sessionCreditsSpent: _searchProvider.totalCreditsSpent,
      researchHistory: updatedHistory,
    );
  }

  void clearError() {
    state = state.copyWith(clearErrorMessage: true, isRateLimited: false);
  }
}
