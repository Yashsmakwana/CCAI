// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roadmap_node_isar.dart';

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const RoadmapNodeIsarSchema = Schema(
  name: r'RoadmapNodeIsar',
  id: -7104369306155500391,
  properties: {
    r'briefDescription': PropertySchema(
      id: 0,
      name: r'briefDescription',
      type: IsarType.string,
    ),
    r'deepDetail': PropertySchema(
      id: 1,
      name: r'deepDetail',
      type: IsarType.string,
    ),
    r'estimatedDuration': PropertySchema(
      id: 2,
      name: r'estimatedDuration',
      type: IsarType.string,
    ),
    r'isCompleted': PropertySchema(
      id: 3,
      name: r'isCompleted',
      type: IsarType.bool,
    ),
    r'isUnlocked': PropertySchema(
      id: 4,
      name: r'isUnlocked',
      type: IsarType.bool,
    ),
    r'nodeId': PropertySchema(
      id: 5,
      name: r'nodeId',
      type: IsarType.string,
    ),
    r'prerequisiteIds': PropertySchema(
      id: 6,
      name: r'prerequisiteIds',
      type: IsarType.stringList,
    ),
    r'skillTags': PropertySchema(
      id: 7,
      name: r'skillTags',
      type: IsarType.stringList,
    ),
    r'tasks': PropertySchema(
      id: 8,
      name: r'tasks',
      type: IsarType.stringList,
    ),
    r'title': PropertySchema(
      id: 9,
      name: r'title',
      type: IsarType.string,
    ),
    r'whyThisMatters': PropertySchema(
      id: 10,
      name: r'whyThisMatters',
      type: IsarType.string,
    )
  },
  estimateSize: _roadmapNodeIsarEstimateSize,
  serialize: _roadmapNodeIsarSerialize,
  deserialize: _roadmapNodeIsarDeserialize,
  deserializeProp: _roadmapNodeIsarDeserializeProp,
);

int _roadmapNodeIsarEstimateSize(
  RoadmapNodeIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.briefDescription;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.deepDetail;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.estimatedDuration;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.nodeId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.prerequisiteIds;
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
    final list = object.skillTags;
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
    final list = object.tasks;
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
    final value = object.title;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.whyThisMatters;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _roadmapNodeIsarSerialize(
  RoadmapNodeIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.briefDescription);
  writer.writeString(offsets[1], object.deepDetail);
  writer.writeString(offsets[2], object.estimatedDuration);
  writer.writeBool(offsets[3], object.isCompleted);
  writer.writeBool(offsets[4], object.isUnlocked);
  writer.writeString(offsets[5], object.nodeId);
  writer.writeStringList(offsets[6], object.prerequisiteIds);
  writer.writeStringList(offsets[7], object.skillTags);
  writer.writeStringList(offsets[8], object.tasks);
  writer.writeString(offsets[9], object.title);
  writer.writeString(offsets[10], object.whyThisMatters);
}

RoadmapNodeIsar _roadmapNodeIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoadmapNodeIsar();
  object.briefDescription = reader.readStringOrNull(offsets[0]);
  object.deepDetail = reader.readStringOrNull(offsets[1]);
  object.estimatedDuration = reader.readStringOrNull(offsets[2]);
  object.isCompleted = reader.readBoolOrNull(offsets[3]);
  object.isUnlocked = reader.readBoolOrNull(offsets[4]);
  object.nodeId = reader.readStringOrNull(offsets[5]);
  object.prerequisiteIds = reader.readStringList(offsets[6]);
  object.skillTags = reader.readStringList(offsets[7]);
  object.tasks = reader.readStringList(offsets[8]);
  object.title = reader.readStringOrNull(offsets[9]);
  object.whyThisMatters = reader.readStringOrNull(offsets[10]);
  return object;
}

P _roadmapNodeIsarDeserializeProp<P>(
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
      return (reader.readBoolOrNull(offset)) as P;
    case 4:
      return (reader.readBoolOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readStringList(offset)) as P;
    case 7:
      return (reader.readStringList(offset)) as P;
    case 8:
      return (reader.readStringList(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension RoadmapNodeIsarQueryFilter
    on QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QFilterCondition> {
  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'briefDescription',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'briefDescription',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'briefDescription',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'briefDescription',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'briefDescription',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'briefDescription',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'briefDescription',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'briefDescription',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'briefDescription',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'briefDescription',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'briefDescription',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      briefDescriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'briefDescription',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'deepDetail',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'deepDetail',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deepDetail',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deepDetail',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deepDetail',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deepDetail',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deepDetail',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deepDetail',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deepDetail',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deepDetail',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deepDetail',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      deepDetailIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deepDetail',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedDurationIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'estimatedDuration',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedDurationIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'estimatedDuration',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedDurationContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'estimatedDuration',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedDurationMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'estimatedDuration',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedDurationIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedDuration',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedDurationIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'estimatedDuration',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      isCompletedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isCompleted',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      isCompletedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isCompleted',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      isCompletedEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isCompleted',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      isUnlockedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isUnlocked',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      isUnlockedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isUnlocked',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      isUnlockedEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isUnlocked',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'nodeId',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'nodeId',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'nodeId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nodeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      nodeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'prerequisiteIds',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'prerequisiteIds',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prerequisiteIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'prerequisiteIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'prerequisiteIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'prerequisiteIds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'prerequisiteIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'prerequisiteIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'prerequisiteIds',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'prerequisiteIds',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prerequisiteIds',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'prerequisiteIds',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'prerequisiteIds',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'prerequisiteIds',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'prerequisiteIds',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'prerequisiteIds',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'prerequisiteIds',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      prerequisiteIdsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'prerequisiteIds',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'skillTags',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'skillTags',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'skillTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'skillTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'skillTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'skillTags',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'skillTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'skillTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'skillTags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'skillTags',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'skillTags',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'skillTags',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'skillTags',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'skillTags',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'skillTags',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'skillTags',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'skillTags',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      skillTagsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'skillTags',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'tasks',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'tasks',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tasks',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tasks',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tasks',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tasks',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tasks',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tasks',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tasks',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tasks',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tasks',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tasks',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tasks',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tasks',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tasks',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tasks',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tasks',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      tasksLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tasks',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleEqualTo(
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleLessThan(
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleBetween(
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleStartsWith(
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleEndsWith(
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

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'whyThisMatters',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'whyThisMatters',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'whyThisMatters',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'whyThisMatters',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'whyThisMatters',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'whyThisMatters',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'whyThisMatters',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'whyThisMatters',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'whyThisMatters',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'whyThisMatters',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'whyThisMatters',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      whyThisMattersIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'whyThisMatters',
        value: '',
      ));
    });
  }
}

extension RoadmapNodeIsarQueryObject
    on QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QFilterCondition> {}
