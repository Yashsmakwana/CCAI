// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'career_dna_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCareerDnaIsarCollection on Isar {
  IsarCollection<CareerDnaIsar> get careerDnaIsars => this.collection();
}

const CareerDnaIsarSchema = CollectionSchema(
  name: r'CareerDnaIsar',
  id: 5359826679148928809,
  properties: {
    r'backgroundSkills': PropertySchema(
      id: 0,
      name: r'backgroundSkills',
      type: IsarType.stringList,
    ),
    r'confidenceScore': PropertySchema(
      id: 1,
      name: r'confidenceScore',
      type: IsarType.double,
    ),
    r'currentProficiency': PropertySchema(
      id: 2,
      name: r'currentProficiency',
      type: IsarType.string,
    ),
    r'isComplete': PropertySchema(
      id: 3,
      name: r'isComplete',
      type: IsarType.bool,
    ),
    r'targetRole': PropertySchema(
      id: 4,
      name: r'targetRole',
      type: IsarType.string,
    )
  },
  estimateSize: _careerDnaIsarEstimateSize,
  serialize: _careerDnaIsarSerialize,
  deserialize: _careerDnaIsarDeserialize,
  deserializeProp: _careerDnaIsarDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _careerDnaIsarGetId,
  getLinks: _careerDnaIsarGetLinks,
  attach: _careerDnaIsarAttach,
  version: '3.1.0+1',
);

int _careerDnaIsarEstimateSize(
  CareerDnaIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final list = object.backgroundSkills;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  {
    final value = object.currentProficiency;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.targetRole;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _careerDnaIsarSerialize(
  CareerDnaIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeStringList(offsets[0], object.backgroundSkills);
  writer.writeDouble(offsets[1], object.confidenceScore);
  writer.writeString(offsets[2], object.currentProficiency);
  writer.writeBool(offsets[3], object.isComplete);
  writer.writeString(offsets[4], object.targetRole);
}

CareerDnaIsar _careerDnaIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CareerDnaIsar();
  object.backgroundSkills = reader.readStringList(offsets[0]);
  object.confidenceScore = reader.readDoubleOrNull(offsets[1]);
  object.currentProficiency = reader.readStringOrNull(offsets[2]);
  object.id = id;
  object.isComplete = reader.readBoolOrNull(offsets[3]);
  object.targetRole = reader.readStringOrNull(offsets[4]);
  return object;
}

P _careerDnaIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringList(offset)) as P;
    case 1:
      return (reader.readDoubleOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readBoolOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _careerDnaIsarGetId(CareerDnaIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _careerDnaIsarGetLinks(CareerDnaIsar object) {
  return [];
}

void _careerDnaIsarAttach(
    IsarCollection<dynamic> col, Id id, CareerDnaIsar object) {
  object.id = id;
}

extension CareerDnaIsarQueryWhereSort
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QWhere> {
  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CareerDnaIsarQueryWhere
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QWhereClause> {
  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension CareerDnaIsarQueryFilter
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QFilterCondition> {
  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'backgroundSkills',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'backgroundSkills',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'backgroundSkills',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'backgroundSkills',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'backgroundSkills',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'backgroundSkills',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'backgroundSkills',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'backgroundSkills',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'backgroundSkills',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'backgroundSkills',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'backgroundSkills',
        value: '',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'backgroundSkills',
        value: '',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'backgroundSkills',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'backgroundSkills',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'backgroundSkills',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'backgroundSkills',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'backgroundSkills',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      backgroundSkillsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'backgroundSkills',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      confidenceScoreIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'confidenceScore',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      confidenceScoreIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'confidenceScore',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      confidenceScoreEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'confidenceScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      confidenceScoreGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'confidenceScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      confidenceScoreLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'confidenceScore',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      confidenceScoreBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'confidenceScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'currentProficiency',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'currentProficiency',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'currentProficiency',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'currentProficiency',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'currentProficiency',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'currentProficiency',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'currentProficiency',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'currentProficiency',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'currentProficiency',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'currentProficiency',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'currentProficiency',
        value: '',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      currentProficiencyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'currentProficiency',
        value: '',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      isCompleteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isComplete',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      isCompleteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isComplete',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      isCompleteEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isComplete',
        value: value,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetRole',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetRole',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetRole',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'targetRole',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetRole',
        value: '',
      ));
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterFilterCondition>
      targetRoleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'targetRole',
        value: '',
      ));
    });
  }
}

extension CareerDnaIsarQueryObject
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QFilterCondition> {}

extension CareerDnaIsarQueryLinks
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QFilterCondition> {}

extension CareerDnaIsarQuerySortBy
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QSortBy> {
  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      sortByConfidenceScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidenceScore', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      sortByConfidenceScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidenceScore', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      sortByCurrentProficiency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentProficiency', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      sortByCurrentProficiencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentProficiency', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy> sortByIsComplete() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isComplete', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      sortByIsCompleteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isComplete', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy> sortByTargetRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      sortByTargetRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.desc);
    });
  }
}

extension CareerDnaIsarQuerySortThenBy
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QSortThenBy> {
  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      thenByConfidenceScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidenceScore', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      thenByConfidenceScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'confidenceScore', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      thenByCurrentProficiency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentProficiency', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      thenByCurrentProficiencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'currentProficiency', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy> thenByIsComplete() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isComplete', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      thenByIsCompleteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isComplete', Sort.desc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy> thenByTargetRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.asc);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QAfterSortBy>
      thenByTargetRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.desc);
    });
  }
}

extension CareerDnaIsarQueryWhereDistinct
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QDistinct> {
  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QDistinct>
      distinctByBackgroundSkills() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'backgroundSkills');
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QDistinct>
      distinctByConfidenceScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'confidenceScore');
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QDistinct>
      distinctByCurrentProficiency({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'currentProficiency',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QDistinct> distinctByIsComplete() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isComplete');
    });
  }

  QueryBuilder<CareerDnaIsar, CareerDnaIsar, QDistinct> distinctByTargetRole(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetRole', caseSensitive: caseSensitive);
    });
  }
}

extension CareerDnaIsarQueryProperty
    on QueryBuilder<CareerDnaIsar, CareerDnaIsar, QQueryProperty> {
  QueryBuilder<CareerDnaIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CareerDnaIsar, List<String>?, QQueryOperations>
      backgroundSkillsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'backgroundSkills');
    });
  }

  QueryBuilder<CareerDnaIsar, double?, QQueryOperations>
      confidenceScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'confidenceScore');
    });
  }

  QueryBuilder<CareerDnaIsar, String?, QQueryOperations>
      currentProficiencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'currentProficiency');
    });
  }

  QueryBuilder<CareerDnaIsar, bool?, QQueryOperations> isCompleteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isComplete');
    });
  }

  QueryBuilder<CareerDnaIsar, String?, QQueryOperations> targetRoleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetRole');
    });
  }
}
