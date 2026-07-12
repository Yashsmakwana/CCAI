import 'package:isar/isar.dart';
import '../../../domain/entities/pacing_preferences.dart';

part 'pacing_preferences_isar.g.dart';

@collection
class PacingPreferencesIsar {
  Id id = 1;

  int? availableHoursPerWeek;
  DateTime? targetDeadline;

  static PacingPreferencesIsar fromEntity(PacingPreferences entity) {
    return PacingPreferencesIsar()
      ..availableHoursPerWeek = entity.availableHoursPerWeek
      ..targetDeadline = entity.targetDeadline;
  }

  PacingPreferences toEntity() {
    return PacingPreferences(
      availableHoursPerWeek: availableHoursPerWeek ?? 0,
      targetDeadline: targetDeadline,
    );
  }
}
