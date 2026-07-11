class GenerationConfig {
  final double? temperature;
  final int? maxTokens;
  final double? topP;

  const GenerationConfig({
    this.temperature,
    this.maxTokens,
    this.topP,
  });
}
