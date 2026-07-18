// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roadmap_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetRoadmapIsarCollection on Isar {
  IsarCollection<RoadmapIsar> get roadmapIsars => this.collection();
}

const RoadmapIsarSchema = CollectionSchema(
  name: r'RoadmapIsar',
  id: -2488419583878015567,
  properties: {
    r'estimatedDuration': PropertySchema(
      id: 0,
      name: r'estimatedDuration',
      type: IsarType.string,
    ),
    r'generatedForRole': PropertySchema(
      id: 1,
      name: r'generatedForRole',
      type: IsarType.string,
    ),
    r'researchPolicy': PropertySchema(
      id: 2,
      name: r'researchPolicy',
      type: IsarType.string,
    ),
    r'roadmapId': PropertySchema(
      id: 3,
      name: r'roadmapId',
      type: IsarType.string,
    ),
    r'stages': PropertySchema(
      id: 4,
      name: r'stages',
      type: IsarType.objectList,
      target: r'RoadmapStageIsar',
    ),
    r'structuralVersion': PropertySchema(
      id: 5,
      name: r'structuralVersion',
      type: IsarType.long,
    ),
    r'summary': PropertySchema(
      id: 6,
      name: r'summary',
      type: IsarType.string,
    ),
    r'title': PropertySchema(
      id: 7,
      name: r'title',
      type: IsarType.string,
    )
  },
  estimateSize: _roadmapIsarEstimateSize,
  serialize: _roadmapIsarSerialize,
  deserialize: _roadmapIsarDeserialize,
  deserializeProp: _roadmapIsarDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {
    r'RoadmapStageIsar': RoadmapStageIsarSchema,
    r'RoadmapNodeIsar': RoadmapNodeIsarSchema,
    r'LearningResourceIsar': LearningResourceIsarSchema
  },
  getId: _roadmapIsarGetId,
  getLinks: _roadmapIsarGetLinks,
  attach: _roadmapIsarAttach,
  version: '3.1.0+1',
);

int _roadmapIsarEstimateSize(
  RoadmapIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.estimatedDuration;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.generatedForRole;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.researchPolicy;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.roadmapId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.stages;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        final offsets = allOffsets[RoadmapStageIsar]!;
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount +=
              RoadmapStageIsarSchema.estimateSize(value, offsets, allOffsets);
        }
      }
    }
  }
  {
    final value = object.summary;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.title;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _roadmapIsarSerialize(
  RoadmapIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.estimatedDuration);
  writer.writeString(offsets[1], object.generatedForRole);
  writer.writeString(offsets[2], object.researchPolicy);
  writer.writeString(offsets[3], object.roadmapId);
  writer.writeObjectList<RoadmapStageIsar>(
    offsets[4],
    allOffsets,
    RoadmapStageIsarSchema.serialize,
    object.stages,
  );
  writer.writeLong(offsets[5], object.structuralVersion);
  writer.writeString(offsets[6], object.summary);
  writer.writeString(offsets[7], object.title);
}

RoadmapIsar _roadmapIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoadmapIsar();
  object.estimatedDuration = reader.readStringOrNull(offsets[0]);
  object.generatedForRole = reader.readStringOrNull(offsets[1]);
  object.id = id;
  object.researchPolicy = reader.readStringOrNull(offsets[2]);
  object.roadmapId = reader.readStringOrNull(offsets[3]);
  object.stages = reader.readObjectList<RoadmapStageIsar>(
    offsets[4],
    RoadmapStageIsarSchema.deserialize,
    allOffsets,
    RoadmapStageIsar(),
  );
  object.structuralVersion = reader.readLongOrNull(offsets[5]);
  object.summary = reader.readStringOrNull(offsets[6]);
  object.title = reader.readStringOrNull(offsets[7]);
  return object;
}

P _roadmapIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readObjectList<RoadmapStageIsar>(
        offset,
        RoadmapStageIsarSchema.deserialize,
        allOffsets,
        RoadmapStageIsar(),
      )) as P;
    case 5:
      return (reader.readLongOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _roadmapIsarGetId(RoadmapIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _roadmapIsarGetLinks(RoadmapIsar object) {
  return [];
}

void _roadmapIsarAttach(
    IsarCollection<dynamic> col, Id id, RoadmapIsar object) {
  object.id = id;
}

extension RoadmapIsarQueryWhereSort
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QWhere> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension RoadmapIsarQueryWhere
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QWhereClause> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterWhereClause> idNotEqualTo(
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

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterWhereClause> idBetween(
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

extension RoadmapIsarQueryFilter
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QFilterCondition> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'estimatedDuration',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'estimatedDuration',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estimatedDuration',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'estimatedDuration',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedDuration',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      estimatedDurationIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'estimatedDuration',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'generatedForRole',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'generatedForRole',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'generatedForRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'generatedForRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'generatedForRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'generatedForRole',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'generatedForRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'generatedForRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'generatedForRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'generatedForRole',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'generatedForRole',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      generatedForRoleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'generatedForRole',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> idBetween(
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

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'researchPolicy',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'researchPolicy',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'researchPolicy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'researchPolicy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'researchPolicy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'researchPolicy',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'researchPolicy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'researchPolicy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'researchPolicy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'researchPolicy',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'researchPolicy',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      researchPolicyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'researchPolicy',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'roadmapId',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'roadmapId',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'roadmapId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'roadmapId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roadmapId',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      roadmapIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'roadmapId',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> stagesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'stages',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'stages',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stages',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stages',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stages',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stages',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stages',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      stagesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'stages',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      structuralVersionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'structuralVersion',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      structuralVersionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'structuralVersion',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      structuralVersionEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'structuralVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      structuralVersionGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'structuralVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      structuralVersionLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'structuralVersion',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      structuralVersionBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'structuralVersion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      summaryIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'summary',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      summaryIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'summary',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> summaryEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'summary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      summaryGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'summary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> summaryLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'summary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> summaryBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'summary',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      summaryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'summary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> summaryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'summary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> summaryContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'summary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> summaryMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'summary',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      summaryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'summary',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      summaryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'summary',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      titleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      titleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'title',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }
}

extension RoadmapIsarQueryObject
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QFilterCondition> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> stagesElement(
      FilterQuery<RoadmapStageIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'stages');
    });
  }
}

extension RoadmapIsarQueryLinks
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QFilterCondition> {}

extension RoadmapIsarQuerySortBy
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QSortBy> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByEstimatedDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDuration', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByEstimatedDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDuration', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByGeneratedForRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'generatedForRole', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByGeneratedForRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'generatedForRole', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortByResearchPolicy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchPolicy', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByResearchPolicyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchPolicy', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortByRoadmapId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapId', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortByRoadmapIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapId', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByStructuralVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'structuralVersion', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      sortByStructuralVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'structuralVersion', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortBySummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summary', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortBySummaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summary', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension RoadmapIsarQuerySortThenBy
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QSortThenBy> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByEstimatedDuration() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDuration', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByEstimatedDurationDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'estimatedDuration', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByGeneratedForRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'generatedForRole', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByGeneratedForRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'generatedForRole', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenByResearchPolicy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchPolicy', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByResearchPolicyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'researchPolicy', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenByRoadmapId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapId', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenByRoadmapIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapId', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByStructuralVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'structuralVersion', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy>
      thenByStructuralVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'structuralVersion', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenBySummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summary', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenBySummaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'summary', Sort.desc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension RoadmapIsarQueryWhereDistinct
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByEstimatedDuration(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'estimatedDuration',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByGeneratedForRole(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'generatedForRole',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByResearchPolicy(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'researchPolicy',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByRoadmapId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roadmapId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct>
      distinctByStructuralVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'structuralVersion');
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctBySummary(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'summary', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByTitle(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }
}

extension RoadmapIsarQueryProperty
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QQueryProperty> {
  QueryBuilder<RoadmapIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations>
      estimatedDurationProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'estimatedDuration');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations>
      generatedForRoleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'generatedForRole');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations>
      researchPolicyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'researchPolicy');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations> roadmapIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roadmapId');
    });
  }

  QueryBuilder<RoadmapIsar, List<RoadmapStageIsar>?, QQueryOperations>
      stagesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stages');
    });
  }

  QueryBuilder<RoadmapIsar, int?, QQueryOperations>
      structuralVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'structuralVersion');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations> summaryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'summary');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }
}
