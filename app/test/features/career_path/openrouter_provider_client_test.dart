import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:careercraft/core/ai/data/openrouter_provider_client.dart';
import 'package:careercraft/core/ai/domain/ai_model_config.dart';
import 'package:careercraft/core/ai/domain/ai_provider.dart';
import 'package:careercraft/core/ai/domain/generation_config.dart';
import 'package:careercraft/core/ai/domain/ai_provider_client.dart';

class MockDio implements Dio {
  final Future<Response> Function(String path, {Object? data, Options? options})? postHandler;

  MockDio({this.postHandler});

  @override
  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    if (postHandler != null) {
      final res = await postHandler!(path, data: data, options: options);
      return res as Response<T>;
    }
    throw UnimplementedError();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('OpenRouterProviderClient', () {
    const config = AIModelConfig(
      provider: AIProvider.openRouter,
      modelId: 'google/gemma-4-26b-a4b-it',
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxTokens: 512,
        topP: 0.9,
      ),
    );

    test('serializes reasoning configurations in request payload', () async {
      var didCall = false;
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          didCall = true;
          expect(path, 'https://openrouter.ai/api/v1/chat/completions');
          
          final payload = data as Map<String, dynamic>;
          expect(payload['model'], 'google/gemma-4-26b-a4b-it');
          expect(payload['temperature'], 0.7);
          expect(payload['max_tokens'], 512);
          expect(payload['top_p'], 0.9);
          expect(payload['reasoning'], {'effort': 'high'});

          final messages = payload['messages'] as List<Map<String, String>>;
          expect(messages[0]['role'], 'system');
          expect(messages[0]['content'], 'You are a career helper');
          expect(messages[1]['role'], 'user');
          expect(messages[1]['content'], 'Hello');

          final headers = options?.headers;
          expect(headers?['Authorization'], 'Bearer test-api-key');

          return Response(
            requestOptions: RequestOptions(path: path),
            data: {
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': 'Hi there!',
                  }
                }
              ]
            },
            statusCode: 200,
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);
      final response = await client.generateText(
        config: config,
        apiKey: 'test-api-key',
        systemPrompt: 'You are a career helper',
        userPrompt: 'Hello',
      );

      expect(didCall, isTrue);
      expect(response, 'Hi there!');
    });

    test('extracts and wraps reasoning_content successfully', () async {
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          return Response(
            requestOptions: RequestOptions(path: path),
            data: {
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': 'Hello, here is the answer.',
                    'reasoning_content': 'Thinking steps...',
                  }
                }
              ]
            },
            statusCode: 200,
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);
      final response = await client.generateText(
        config: config,
        apiKey: 'test-api-key',
        systemPrompt: 'Sys',
        userPrompt: 'User',
      );

      expect(
        response,
        '<thought>\nThinking steps...\n</thought>\nHello, here is the answer.',
      );
    });

    test('extracts and wraps reasoning successfully', () async {
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          return Response(
            requestOptions: RequestOptions(path: path),
            data: {
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': 'Response text',
                    'reasoning': 'I am reasoning.',
                  }
                }
              ]
            },
            statusCode: 200,
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);
      final response = await client.generateText(
        config: config,
        apiKey: 'test-api-key',
        systemPrompt: 'Sys',
        userPrompt: 'User',
      );

      expect(
        response,
        '<thought>\nI am reasoning.\n</thought>\nResponse text',
      );
    });

    test('extracts and wraps reasoning_details successfully', () async {
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          return Response(
            requestOptions: RequestOptions(path: path),
            data: {
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': 'Response text',
                    'reasoning_details': 'Detailed reasoning steps.',
                  }
                }
              ]
            },
            statusCode: 200,
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);
      final response = await client.generateText(
        config: config,
        apiKey: 'test-api-key',
        systemPrompt: 'Sys',
        userPrompt: 'User',
      );

      expect(
        response,
        '<thought>\nDetailed reasoning steps.\n</thought>\nResponse text',
      );
    });

    test('converts list reasoning to multiline string', () async {
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          return Response(
            requestOptions: RequestOptions(path: path),
            data: {
              'choices': [
                {
                  'message': {
                    'role': 'assistant',
                    'content': 'Final answer',
                    'reasoning': ['Step 1', 'Step 2'],
                  }
                }
              ]
            },
            statusCode: 200,
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);
      final response = await client.generateText(
        config: config,
        apiKey: 'test-api-key',
        systemPrompt: 'Sys',
        userPrompt: 'User',
      );

      expect(
        response,
        '<thought>\nStep 1\nStep 2\n</thought>\nFinal answer',
      );
    });

    test('propagates authorization/api key errors correctly', () async {
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          throw DioException(
            requestOptions: RequestOptions(path: path),
            response: Response(
              requestOptions: RequestOptions(path: path),
              statusCode: 401,
            ),
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);

      expect(
        () => client.generateText(
          config: config,
          apiKey: 'invalid-key',
          systemPrompt: 'Sys',
          userPrompt: 'User',
        ),
        throwsA(
          isA<AIFailure>()
              .having((e) => e.type, 'type', AIFailureType.nonRetryable)
              .having((e) => e.message, 'message', contains('Invalid API Key')),
        ),
      );
    });

    test('propagates rate limits correctly with retryAfter duration', () async {
      final mockDio = MockDio(
        postHandler: (path, {data, options}) async {
          throw DioException(
            requestOptions: RequestOptions(path: path),
            response: Response(
              requestOptions: RequestOptions(path: path),
              headers: Headers()..add('retry-after', '30'),
              statusCode: 429,
            ),
          );
        },
      );

      final client = OpenRouterProviderClient(mockDio);

      expect(
        () => client.generateText(
          config: config,
          apiKey: 'key',
          systemPrompt: 'Sys',
          userPrompt: 'User',
        ),
        throwsA(
          isA<AIFailure>()
              .having((e) => e.type, 'type', AIFailureType.transient)
              .having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 30)),
        ),
      );
    });
  });
}
