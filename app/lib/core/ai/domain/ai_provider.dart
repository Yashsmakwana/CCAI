enum AIProvider {
  openRouter,
  openAI,
  anthropic,
  gemini,
  groq,
}

extension AIProviderExtension on AIProvider {
  String get displayName {
    switch (this) {
      case AIProvider.openRouter:
        return 'OpenRouter';
      case AIProvider.openAI:
        return 'OpenAI';
      case AIProvider.anthropic:
        return 'Anthropic';
      case AIProvider.gemini:
        return 'Google Gemini';
      case AIProvider.groq:
        return 'Groq';
    }
  }
}
