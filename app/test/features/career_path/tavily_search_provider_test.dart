import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';
import 'package:careercraft/features/career_path/data/repositories/tavily_search_provider.dart';
import 'package:careercraft/features/career_path/data/utils/tavily_rate_limiter.dart';

class FakeSecureCredentialStore extends SecureCredentialStore {
  final Map<String, String> _keys = {};

  void setMockKey(String provider, String key) {
    _keys[provider] = key;
  }

  @override
  Future<String?> getApiKey(String providerName) async {
    return _keys[providerName];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TavilyRateLimiter Tests', () {
    test('enforces max 100 RPM limit across concurrent executions', () async {
      final limiter = TavilyRateLimiter(
        maxRequestsPerMinute: 10,
        windowDuration: const Duration(milliseconds: 500),
      );

      final List<DateTime> executionTimes = [];

      final futures = List.generate(25, (index) {
        return limiter.runThrottled(() async {
          executionTimes.add(DateTime.now());
          return index;
        });
      });

      final results = await Future.wait(futures);

      expect(results.length, 25);
      expect(limiter.activeRequestCount, lessThanOrEqualTo(10));

      // Verify no more than 10 executions occurred within any 500ms window
      for (int i = 0; i < executionTimes.length; i++) {
        final windowStart = executionTimes[i];
        final countInWindow = executionTimes.where((t) {
          final diff = t.difference(windowStart);
          return diff >= Duration.zero && diff < const Duration(milliseconds: 500);
        }).length;

        expect(countInWindow, lessThanOrEqualTo(10),
            reason: 'Execution burst at index $i violated rate limit ceiling');
      }
    });
  });

  group('TavilySearchProvider API & Error Tests', () {
    late Dio dio;
    late FakeSecureCredentialStore credStore;
    late TavilyRateLimiter rateLimiter;
    late TavilySearchProvider provider;

    setUp(() {
      dio = Dio();
      credStore = FakeSecureCredentialStore();
      rateLimiter = TavilyRateLimiter(maxRequestsPerMinute: 100);
      provider = TavilySearchProvider(dio, credStore, rateLimiter: rateLimiter);
    });

    test('returns failure response cleanly on missing API key', () async {
      final response = await provider.searchDetailed('flutter riverpod');

      expect(response.isSuccess, isFalse);
      expect(response.statusCode, 401);
      expect(response.errorMessage, contains('Missing Tavily API Key'));
    });

    test('parses Tavily success response and credit consumption', () async {
      credStore.setMockKey('tavily', 'test_tavily_key');

      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        expect(options.path, 'https://api.tavily.com/search');
        final data = options.data as Map;
        expect(data['api_key'], 'test_tavily_key');
        expect(data['search_depth'], 'basic');

        return ResponseBody.fromString(
          '{"results":[{"title":"Riverpod Docs","url":"https://riverpod.dev","content":"Riverpod state management"}],"usage":{"credits":1}}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await provider.searchDetailed('riverpod', searchDepth: 'basic');

      expect(response.isSuccess, isTrue);
      expect(response.results.length, 1);
      expect(response.results[0]['title'], 'Riverpod Docs');
      expect(response.creditsUsed, 1);
      expect(provider.totalCreditsSpent, 1);
    });

    test('parses advanced depth queries and calculates credits', () async {
      credStore.setMockKey('tavily', 'test_tavily_key');

      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        final data = options.data as Map;
        expect(data['search_depth'], 'advanced');

        return ResponseBody.fromString(
          '{"results":[{"title":"Advanced AI","url":"https://example.com","content":"Deep content"}],"usage":{"credits":2}}',
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await provider.searchDetailed('AI Architecture', searchDepth: 'advanced');

      expect(response.isSuccess, isTrue);
      expect(response.creditsUsed, 2);
      expect(provider.totalCreditsSpent, 2);
    });

    test('handles HTTP 429 rate limits with retries and flags isRateLimited', () async {
      credStore.setMockKey('tavily', 'test_tavily_key');
      int callCount = 0;

      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        callCount++;
        return ResponseBody.fromString(
          '{"error": "Rate limit exceeded"}',
          429,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await provider.searchDetailed('stress query', max429Retries: 2);

      expect(response.isSuccess, isFalse);
      expect(response.statusCode, 429);
      expect(response.isRateLimited, isTrue);
      expect(callCount, 3); // initial attempt + 2 retries
    });

    test('handles 30-second timeout error gracefully', () async {
      credStore.setMockKey('tavily', 'test_tavily_key');

      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
          error: 'Receive timeout',
        );
      });

      final response = await provider.searchDetailed('timeout query');

      expect(response.isSuccess, isFalse);
      expect(response.statusCode, 408);
      expect(response.errorMessage, contains('timed out'));
    });

    test('handles HTTP 500 server error cleanly without throwing', () async {
      credStore.setMockKey('tavily', 'test_tavily_key');

      dio.httpClientAdapter = _MockHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          '{"error": "Internal Server Error"}',
          500,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final response = await provider.searchDetailed('server error query');

      expect(response.isSuccess, isFalse);
      expect(response.statusCode, 500);
      expect(response.errorMessage, contains('server error'));
    });
  });
}

class _MockHttpClientAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) _handler;

  _MockHttpClientAdapter(this._handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
