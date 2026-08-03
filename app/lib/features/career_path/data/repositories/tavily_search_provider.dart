import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:careercraft/core/logger/app_logger.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import '../utils/tavily_rate_limiter.dart';

/// Structured response from the Tavily Search API.
class TavilySearchResponse {
  final bool isSuccess;
  final List<Map<String, String>> results;
  final int creditsUsed;
  final String? errorMessage;
  final int? statusCode;
  final bool isRateLimited;

  const TavilySearchResponse({
    required this.isSuccess,
    this.results = const [],
    this.creditsUsed = 0,
    this.errorMessage,
    this.statusCode,
    this.isRateLimited = false,
  });

  factory TavilySearchResponse.success({
    required List<Map<String, String>> results,
    required int creditsUsed,
  }) {
    return TavilySearchResponse(
      isSuccess: true,
      results: results,
      creditsUsed: creditsUsed,
    );
  }

  factory TavilySearchResponse.failure({
    required String errorMessage,
    int? statusCode,
    bool isRateLimited = false,
  }) {
    return TavilySearchResponse(
      isSuccess: false,
      errorMessage: errorMessage,
      statusCode: statusCode,
      isRateLimited: isRateLimited,
    );
  }
}

/// HTTP repository for Tavily Web Search API.
/// Enforces client-side rate limits (100 RPM), exponential backoff on 429,
/// and credit expenditure tracking.
class TavilySearchProvider {
  final Dio _dio;
  final SecureCredentialStore _credStore;
  final TavilyRateLimiter _rateLimiter;
  final Random _random = Random();

  int _totalCreditsSpent = 0;

  TavilySearchProvider(
    this._dio,
    this._credStore, {
    TavilyRateLimiter? rateLimiter,
  }) : _rateLimiter = rateLimiter ?? TavilyRateLimiter(maxRequestsPerMinute: 100);

  /// Cumulative credits expended across all searches in this session.
  int get totalCreditsSpent => _totalCreditsSpent;

  /// Backwards-compatible simple search signature returning plain map list.
  Future<List<Map<String, String>>> search(String query, {int limit = 5}) async {
    final response = await searchDetailed(query, limit: limit, searchDepth: 'basic');
    return response.results;
  }

  /// Comprehensive search method supporting credit tracking, depth control,
  /// rate-limiting queueing, and 429 exponential backoff with jitter.
  Future<TavilySearchResponse> searchDetailed(
    String query, {
    int limit = 5,
    String searchDepth = 'basic',
    int max429Retries = 3,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return TavilySearchResponse.success(results: const [], creditsUsed: 0);
    }

    // 1. Resolve API key
    var apiKey = Platform.environment['TAVILY_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      apiKey = await _credStore.getApiKey('tavily');
    }

    if (apiKey == null || apiKey.trim().isEmpty) {
      appLogger.w('Tavily search invoked without an API key.');
      return TavilySearchResponse.failure(
        errorMessage: 'Missing Tavily API Key. Please configure your API key in Settings.',
        statusCode: 401,
      );
    }

    final cleanApiKey = apiKey.trim();

    // 2. Execute through client-side rate limiter guard (100 RPM ceiling)
    return _rateLimiter.runThrottled(() async {
      return _executeWithRetry(
        cleanApiKey: cleanApiKey,
        query: trimmedQuery,
        limit: limit,
        searchDepth: searchDepth,
        maxRetries: max429Retries,
      );
    });
  }

  Future<TavilySearchResponse> _executeWithRetry({
    required String cleanApiKey,
    required String query,
    required int limit,
    required String searchDepth,
    required int maxRetries,
  }) async {
    int attempt = 0;

    while (attempt <= maxRetries) {
      try {
        final response = await _dio.post(
          'https://api.tavily.com/search',
          data: {
            'api_key': cleanApiKey,
            'query': query,
            'max_results': limit,
            'search_depth': searchDepth, // 'basic' (1 credit) vs 'advanced' (>1 credit)
            'include_raw_content': false,
          },
          options: Options(
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'Authorization': 'Bearer $cleanApiKey',
              'Content-Type': 'application/json',
            },
          ),
        );

        if (response.statusCode == 200 && response.data != null) {
          final data = response.data as Map;

          // Parse Tavily usage.credits from response payload
          int credits = 0;
          if (data['usage'] is Map && data['usage']['credits'] != null) {
            credits = int.tryParse(data['usage']['credits'].toString()) ?? 0;
          } else if (data['credits'] != null) {
            credits = int.tryParse(data['credits'].toString()) ?? 0;
          } else {
            // Default credit cost estimation: 1 for basic, 2 for advanced
            credits = searchDepth == 'advanced' ? 2 : 1;
          }

          _totalCreditsSpent += credits;

          final rawResults = data['results'] as List?;
          final List<Map<String, String>> parsed = [];

          if (rawResults != null) {
            for (final item in rawResults) {
              if (item is Map) {
                parsed.add({
                  'title': item['title']?.toString() ?? '',
                  'url': item['url']?.toString() ?? '',
                  'content': item['content']?.toString() ?? '',
                  'published_date': item['published_date']?.toString() ?? '',
                });
              }
            }
          }

          return TavilySearchResponse.success(
            results: parsed,
            creditsUsed: credits,
          );
        }

        // Handle non-200 responses
        final statusCode = response.statusCode;
        if (statusCode == 429) {
          if (attempt < maxRetries) {
            attempt++;
            final backoffMs = _calculateExponentialBackoff(attempt);
            appLogger.w('Tavily API HTTP 429 Rate Limit encountered. Retrying attempt $attempt in ${backoffMs}ms...');
            await Future.delayed(Duration(milliseconds: backoffMs));
            continue;
          }
          return TavilySearchResponse.failure(
            errorMessage: 'Tavily rate limit exceeded (HTTP 429). Please wait before retrying.',
            statusCode: 429,
            isRateLimited: true,
          );
        }

        return _handleHttpErrorStatusCode(statusCode, response.statusMessage);
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;

        if (statusCode == 429) {
          if (attempt < maxRetries) {
            attempt++;
            final backoffMs = _calculateExponentialBackoff(attempt);
            appLogger.w('Tavily API Dio 429 Rate Limit. Retrying attempt $attempt in ${backoffMs}ms...');
            await Future.delayed(Duration(milliseconds: backoffMs));
            continue;
          }
          return TavilySearchResponse.failure(
            errorMessage: 'Tavily API Rate limit reached (HTTP 429). Throttling active.',
            statusCode: 429,
            isRateLimited: true,
          );
        }

        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          appLogger.e('Tavily request timeout (30s limit exceeded)', error: e);
          return TavilySearchResponse.failure(
            errorMessage: 'Tavily search request timed out after 30 seconds. Check connection.',
            statusCode: 408,
          );
        }

        appLogger.e('Tavily search HTTP exception', error: e);
        return _handleHttpErrorStatusCode(statusCode, e.message);
      } catch (e) {
        appLogger.e('Unexpected Tavily search error', error: e);
        return TavilySearchResponse.failure(
          errorMessage: 'An unexpected error occurred during search: $e',
        );
      }
    }

    return TavilySearchResponse.failure(
      errorMessage: 'Tavily request failed after retries.',
      statusCode: 429,
      isRateLimited: true,
    );
  }

  int _calculateExponentialBackoff(int attempt) {
    // Base 1000ms * 2^attempt + jitter (0 - 500ms)
    final base = 1000 * pow(2, attempt - 1).toInt();
    final jitter = _random.nextInt(500);
    return base + jitter;
  }

  TavilySearchResponse _handleHttpErrorStatusCode(int? statusCode, String? message) {
    switch (statusCode) {
      case 400:
        return TavilySearchResponse.failure(
          errorMessage: 'Invalid request payload sent to Tavily API.',
          statusCode: 400,
        );
      case 401:
        return TavilySearchResponse.failure(
          errorMessage: 'Invalid or expired Tavily API Key (HTTP 401).',
          statusCode: 401,
        );
      case 403:
        return TavilySearchResponse.failure(
          errorMessage: 'Access forbidden for Tavily API Key (HTTP 403).',
          statusCode: 403,
        );
      case 500:
      case 502:
      case 503:
        return TavilySearchResponse.failure(
          errorMessage: 'Tavily Search server error (HTTP $statusCode). Please try again later.',
          statusCode: statusCode,
        );
      default:
        return TavilySearchResponse.failure(
          errorMessage: message ?? 'Failed to complete search query (HTTP ${statusCode ?? 'Unknown'}).',
          statusCode: statusCode,
        );
    }
  }
}
