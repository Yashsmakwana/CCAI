/// @repograph
/// version: 1
/// node: CareerDNA
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class CareerDNA {
  final String targetRole;
  final String currentProficiency;
  final List<String> backgroundSkills;
  final double confidenceScore;
  final bool isComplete;

  CareerDNA({
    this.targetRole = '',
    this.currentProficiency = '',
    this.backgroundSkills = const [],
    this.confidenceScore = 0.0,
    this.isComplete = false,
  });

  CareerDNA copyWith({
    String? targetRole,
    String? currentProficiency,
    List<String>? backgroundSkills,
    double? confidenceScore,
    bool? isComplete,
  }) {
    return CareerDNA(
      targetRole: targetRole ?? this.targetRole,
      currentProficiency: currentProficiency ?? this.currentProficiency,
      backgroundSkills: backgroundSkills ?? this.backgroundSkills,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      isComplete: isComplete ?? this.isComplete,
    );
  }
}
