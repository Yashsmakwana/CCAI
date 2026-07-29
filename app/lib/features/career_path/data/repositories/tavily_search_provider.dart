import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:careercraft/core/ai/data/secure_credential_store.dart';

/// @repograph
/// version: 1
/// node: TavilySearchProvider
/// type: repository
/// depends_on:
///   - SecureCredentialStore
/// owns: []
/// @end
class TavilySearchProvider {
  final Dio _dio;
  final SecureCredentialStore _credStore;

  TavilySearchProvider(this._dio, this._credStore);

  Future<List<Map<String, String>>> search(String query, {int limit = 5}) async {
    try {
      // 1. Resolve api key from environment or secure credential store
      var apiKey = Platform.environment['TAVILY_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        apiKey = await _credStore.getApiKey('tavily');
      }

      if (apiKey == null || apiKey.trim().isEmpty) {
        return const [];
      }

      // 2. Make post request to Tavily API with Authorization header
      final response = await _dio.post(
        'https://api.tavily.com/search',
        data: {
          'api_key': apiKey.trim(),
          'query': query,
          'max_results': limit,
          'include_raw_content': false,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${apiKey.trim()}',
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['results'] as List?;
        if (results == null) return const [];

        final List<Map<String, String>> parsed = [];
        for (final item in results) {
          if (item is Map) {
            parsed.add({
              'title': item['title']?.toString() ?? '',
              'url': item['url']?.toString() ?? '',
              'content': item['content']?.toString() ?? '',
            });
          }
        }
        return parsed;
      }
    } catch (e) {
      // Fail gracefully and return empty list rather than crashing, but log the error
      debugPrint('Tavily search failed: $e');
    }
    return const [];
  }
}
