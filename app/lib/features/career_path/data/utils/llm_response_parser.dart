import 'dart:convert';

class LlmResponseParser {
  /// Extracts JSON content from raw LLM responses, stripping code fences and prose.
  static String extractJson(String response) {
    final cleaned = response.trim();

    // 1. Try decoding the entire cleaned response first
    try {
      jsonDecode(cleaned);
      return cleaned;
    } catch (_) {}

    // 2. Try parsing all markdown code fences
    final RegExp blockRegex = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final matches = blockRegex.allMatches(cleaned);
    for (final match in matches) {
      final block = match.group(1)!.trim();
      try {
        jsonDecode(block);
        return block;
      } catch (_) {}
    }

    // 3. Try finding any valid JSON object substring using brace balancing
    final firstBrace = cleaned.indexOf('{');
    final lastBrace = cleaned.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
      final openBraces = <int>[];
      final closeBraces = <int>[];
      for (var i = 0; i < cleaned.length; i++) {
        if (cleaned[i] == '{') openBraces.add(i);
        if (cleaned[i] == '}') closeBraces.add(i);
      }

      for (final open in openBraces) {
        for (final close in closeBraces.reversed) {
          if (close > open) {
            final candidate = cleaned.substring(open, close + 1);
            try {
              jsonDecode(candidate);
              return candidate;
            } catch (_) {}
          }
        }
      }
    }

    // 4. Default fallback: slice from first to last brace
    if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
      return cleaned.substring(firstBrace, lastBrace + 1);
    }

    return cleaned;
  }

  /// Extracts JSON Array content (e.g. for queries list) from raw responses.
  static String extractJsonArray(String response) {
    final cleaned = response.trim();

    // 1. Try decoding the entire cleaned response first
    try {
      jsonDecode(cleaned);
      return cleaned;
    } catch (_) {}

    // 2. Try parsing all markdown code fences
    final RegExp blockRegex = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final matches = blockRegex.allMatches(cleaned);
    for (final match in matches) {
      final block = match.group(1)!.trim();
      try {
        jsonDecode(block);
        return block;
      } catch (_) {}
    }

    // 3. Try finding any valid JSON array substring using bracket balancing
    final firstBracket = cleaned.indexOf('[');
    final lastBracket = cleaned.lastIndexOf(']');
    if (firstBracket != -1 && lastBracket != -1 && lastBracket > firstBracket) {
      final openBrackets = <int>[];
      final closeBrackets = <int>[];
      for (var i = 0; i < cleaned.length; i++) {
        if (cleaned[i] == '[') openBrackets.add(i);
        if (cleaned[i] == ']') closeBrackets.add(i);
      }

      for (final open in openBrackets) {
        for (final close in closeBrackets.reversed) {
          if (close > open) {
            final candidate = cleaned.substring(open, close + 1);
            try {
              jsonDecode(candidate);
              return candidate;
            } catch (_) {}
          }
        }
      }
    }

    // 4. Default fallback: slice from first to last bracket
    if (firstBracket != -1 && lastBracket != -1 && lastBracket > firstBracket) {
      return cleaned.substring(firstBracket, lastBracket + 1);
    }

    return cleaned;
  }
}
