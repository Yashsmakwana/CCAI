enum AIProvider {
  openRouter,
}

extension AIProviderExtension on AIProvider {
  String get displayName {
    switch (this) {
      case AIProvider.openRouter:
        return 'OpenRouter';
    }
  }
}
