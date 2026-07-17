enum ResearchPolicyType {
  direct,
  fast,
  deep,
}

class ResearchPolicy {
  final ResearchPolicyType type;
  final String name;
  final String description;
  final int maxQueries;
  final List<String> targetSources;
  final Duration cacheTtl;
  final bool enableReranking;

  const ResearchPolicy({
    required this.type,
    required this.name,
    required this.description,
    required this.maxQueries,
    required this.targetSources,
    required this.cacheTtl,
    required this.enableReranking,
  });

  static const direct = ResearchPolicy(
    type: ResearchPolicyType.direct,
    name: 'Speed First',
    description: 'Generates instantly using internal AI knowledge. No web searches are performed.',
    maxQueries: 0,
    targetSources: [],
    cacheTtl: Duration.zero,
    enableReranking: false,
  );

  static const fast = ResearchPolicy(
    type: ResearchPolicyType.fast,
    name: 'Balanced',
    description: 'Verifies the official documentation and package ecosystem in real-time (~1.5s).',
    maxQueries: 2,
    targetSources: ['Official Docs', 'Package Registries'],
    cacheTtl: Duration(days: 30),
    enableReranking: false,
  );

  static const deep = ResearchPolicy(
    type: ResearchPolicyType.deep,
    name: 'Maximum Accuracy',
    description: 'Conducts a deep ecosystem scan including production code examples and community guides (~3.0s).',
    maxQueries: 5,
    targetSources: ['Official Docs', 'GitHub Repositories', 'StackOverflow', 'Community Forums'],
    cacheTtl: Duration(days: 7),
    enableReranking: true,
  );

  static const List<ResearchPolicy> list = [direct, fast, deep];

  static ResearchPolicy fromTypeName(String? name) {
    if (name == null) return direct;
    return list.firstWhere(
      (p) => p.type.name == name,
      orElse: () => direct,
    );
  }
}
