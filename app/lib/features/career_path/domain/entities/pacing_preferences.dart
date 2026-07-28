/// @repograph
/// version: 1
/// node: PacingPreferences
/// type: entity
/// depends_on: []
/// owns: []
/// @end
class PacingPreferences {
  final int availableHoursPerWeek;
  final DateTime? targetDeadline;

  const PacingPreferences({
    required this.availableHoursPerWeek,
    this.targetDeadline,
  });

  PacingPreferences copyWith({
    int? availableHoursPerWeek,
    DateTime? targetDeadline,
  }) {
    return PacingPreferences(
      availableHoursPerWeek: availableHoursPerWeek ?? this.availableHoursPerWeek,
      targetDeadline: targetDeadline ?? this.targetDeadline,
    );
  }
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PacingPreferences &&
          runtimeType == other.runtimeType &&
          availableHoursPerWeek == other.availableHoursPerWeek &&
          targetDeadline == other.targetDeadline;

  @override
  int get hashCode =>
      availableHoursPerWeek.hashCode ^
      targetDeadline.hashCode;
}
