import 'package:isar/isar.dart';
import '../../../domain/entities/career_dna.dart';

part 'career_dna_isar.g.dart';

/// @repograph
/// version: 1
/// node: CareerDnaIsar
/// type: model
/// depends_on:
///   - CareerDNA
/// owns: []
/// @end
@collection
class CareerDnaIsar {
  Id id = 1;

  String? targetRole;
  String? currentProficiency;
  List<String>? backgroundSkills;
  double? confidenceScore;
  bool? isComplete;

  // Mapper from Domain to Isar
  static CareerDnaIsar fromEntity(CareerDNA entity) {
    return CareerDnaIsar()
      ..targetRole = entity.targetRole
      ..currentProficiency = entity.currentProficiency
      ..backgroundSkills = entity.backgroundSkills
      ..confidenceScore = entity.confidenceScore
      ..isComplete = entity.isComplete;
  }

  // Mapper from Isar to Domain
  CareerDNA toEntity() {
    return CareerDNA(
      targetRole: targetRole ?? '',
      currentProficiency: currentProficiency ?? '',
      backgroundSkills: backgroundSkills ?? [],
      confidenceScore: confidenceScore ?? 0.0,
      isComplete: isComplete ?? false,
    );
  }
}
