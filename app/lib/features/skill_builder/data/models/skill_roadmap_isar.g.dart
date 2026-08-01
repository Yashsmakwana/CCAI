// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_roadmap_isar.dart';

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const SkillRoadmapIsarSchema = Schema(
  name: r'SkillRoadmapIsar',
  id: 7445932518114452852,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'nodeKeys': PropertySchema(
      id: 1,
      name: r'nodeKeys',
      type: IsarType.stringList,
    ),
    r'nodeValues': PropertySchema(
      id: 2,
      name: r'nodeValues',
      type: IsarType.objectList,
      target: r'SkillNodeIsar',
    ),
    r'roadmapId': PropertySchema(
      id: 3,
      name: r'roadmapId',
      type: IsarType.string,
    ),
    r'sessionId': PropertySchema(
      id: 4,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'targetRole': PropertySchema(
      id: 5,
      name: r'targetRole',
      type: IsarType.string,
    ),
    r'targetSkill': PropertySchema(
      id: 6,
      name: r'targetSkill',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 7,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _skillRoadmapIsarEstimateSize,
  serialize: _skillRoadmapIsarSerialize,
  deserialize: _skillRoadmapIsarDeserialize,
  deserializeProp: _skillRoadmapIsarDeserializeProp,
);

int _skillRoadmapIsarEstimateSize(
  SkillRoadmapIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final list = object.nodeKeys;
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
    final list = object.nodeValues;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        final offsets = allOffsets[SkillNodeIsar]!;
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount +=
              SkillNodeIsarSchema.estimateSize(value, offsets, allOffsets);
        }
      }
    }
  }
  {
    final value = object.roadmapId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.sessionId;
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
  {
    final value = object.targetSkill;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _skillRoadmapIsarSerialize(
  SkillRoadmapIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeStringList(offsets[1], object.nodeKeys);
  writer.writeObjectList<SkillNodeIsar>(
    offsets[2],
    allOffsets,
    SkillNodeIsarSchema.serialize,
    object.nodeValues,
  );
  writer.writeString(offsets[3], object.roadmapId);
  writer.writeString(offsets[4], object.sessionId);
  writer.writeString(offsets[5], object.targetRole);
  writer.writeString(offsets[6], object.targetSkill);
  writer.writeDateTime(offsets[7], object.updatedAt);
}

SkillRoadmapIsar _skillRoadmapIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillRoadmapIsar();
  object.createdAt = reader.readDateTimeOrNull(offsets[0]);
  object.nodeKeys = reader.readStringList(offsets[1]);
  object.nodeValues = reader.readObjectList<SkillNodeIsar>(
    offsets[2],
    SkillNodeIsarSchema.deserialize,
    allOffsets,
    SkillNodeIsar(),
  );
  object.roadmapId = reader.readStringOrNull(offsets[3]);
  object.sessionId = reader.readStringOrNull(offsets[4]);
  object.targetRole = reader.readStringOrNull(offsets[5]);
  object.targetSkill = reader.readStringOrNull(offsets[6]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[7]);
  return object;
}

P _skillRoadmapIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 1:
      return (reader.readStringList(offset)) as P;
    case 2:
      return (reader.readObjectList<SkillNodeIsar>(
        offset,
        SkillNodeIsarSchema.deserialize,
        allOffsets,
        SkillNodeIsar(),
      )) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension SkillRoadmapIsarQueryFilter
    on QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QFilterCondition> {
  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      createdAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdAt',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      createdAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdAt',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      createdAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      createdAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      createdAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'nodeKeys',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'nodeKeys',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nodeKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nodeKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nodeKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nodeKeys',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nodeKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nodeKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nodeKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nodeKeys',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nodeKeys',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nodeKeys',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeKeys',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeKeys',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeKeys',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeKeys',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeKeys',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeKeysLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeKeys',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'nodeValues',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'nodeValues',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeValues',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeValues',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeValues',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeValues',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeValues',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodeValues',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      roadmapIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'roadmapId',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      roadmapIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'roadmapId',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      roadmapIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'roadmapId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      roadmapIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'roadmapId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      roadmapIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roadmapId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      roadmapIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'roadmapId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sessionId',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sessionId',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sessionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sessionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetRoleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetRole',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetRoleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetRole',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetRoleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetRoleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'targetRole',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetRoleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetRole',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetRoleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'targetRole',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetSkill',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetSkill',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetSkill',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetSkill',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetSkill',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetSkill',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'targetSkill',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'targetSkill',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'targetSkill',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'targetSkill',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetSkill',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      targetSkillIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'targetSkill',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      updatedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      updatedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SkillRoadmapIsarQueryObject
    on QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QFilterCondition> {
  QueryBuilder<SkillRoadmapIsar, SkillRoadmapIsar, QAfterFilterCondition>
      nodeValuesElement(FilterQuery<SkillNodeIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'nodeValues');
    });
  }
}
