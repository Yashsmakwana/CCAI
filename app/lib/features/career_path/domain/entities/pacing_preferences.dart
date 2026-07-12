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
}
