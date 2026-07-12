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
    r'completedAt': PropertySchema(
      id: 1,
      name: r'completedAt',
      type: IsarType.dateTime,
    ),
    r'deepDetail': PropertySchema(
      id: 2,
      name: r'deepDetail',
      type: IsarType.string,
    ),
    r'estimatedDuration': PropertySchema(
      id: 3,
      name: r'estimatedDuration',
      type: IsarType.string,
    ),
    r'estimatedEffortHours': PropertySchema(
      id: 4,
      name: r'estimatedEffortHours',
      type: IsarType.long,
    ),
    r'milestoneCompletionKeys': PropertySchema(
      id: 5,
      name: r'milestoneCompletionKeys',
      type: IsarType.stringList,
    ),
    r'milestoneCompletionValues': PropertySchema(
      id: 6,
      name: r'milestoneCompletionValues',
      type: IsarType.boolList,
    ),
    r'milestones': PropertySchema(
      id: 7,
      name: r'milestones',
      type: IsarType.stringList,
    ),
    r'nodeId': PropertySchema(
      id: 8,
      name: r'nodeId',
      type: IsarType.string,
    ),
    r'prerequisiteIds': PropertySchema(
      id: 9,
      name: r'prerequisiteIds',
      type: IsarType.stringList,
    ),
    r'refinedEffortHours': PropertySchema(
      id: 10,
      name: r'refinedEffortHours',
      type: IsarType.long,
    ),
    r'resources': PropertySchema(
      id: 11,
      name: r'resources',
      type: IsarType.objectList,
      target: r'LearningResourceIsar',
    ),
    r'scheduledEndDate': PropertySchema(
      id: 12,
      name: r'scheduledEndDate',
      type: IsarType.dateTime,
    ),
    r'scheduledStartDate': PropertySchema(
      id: 13,
      name: r'scheduledStartDate',
      type: IsarType.dateTime,
    ),
    r'skillTags': PropertySchema(
      id: 14,
      name: r'skillTags',
      type: IsarType.stringList,
    ),
    r'startedAt': PropertySchema(
      id: 15,
      name: r'startedAt',
      type: IsarType.dateTime,
    ),
    r'status': PropertySchema(
      id: 16,
      name: r'status',
      type: IsarType.string,
    ),
    r'taskCompletionKeys': PropertySchema(
      id: 17,
      name: r'taskCompletionKeys',
      type: IsarType.stringList,
    ),
    r'taskCompletionValues': PropertySchema(
      id: 18,
      name: r'taskCompletionValues',
      type: IsarType.boolList,
    ),
    r'tasks': PropertySchema(
      id: 19,
      name: r'tasks',
      type: IsarType.stringList,
    ),
    r'title': PropertySchema(
      id: 20,
      name: r'title',
      type: IsarType.string,
    ),
    r'whyThisMatters': PropertySchema(
      id: 21,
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
    final list = object.milestoneCompletionKeys;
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
    final value = object.milestoneCompletionValues;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final list = object.milestones;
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
    final list = object.resources;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        final offsets = allOffsets[LearningResourceIsar]!;
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += LearningResourceIsarSchema.estimateSize(
              value, offsets, allOffsets);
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
    final value = object.status;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.taskCompletionKeys;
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
    final value = object.taskCompletionValues;
    if (value != null) {
      bytesCount += 3 + value.length;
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
  writer.writeDateTime(offsets[1], object.completedAt);
  writer.writeString(offsets[2], object.deepDetail);
  writer.writeString(offsets[3], object.estimatedDuration);
  writer.writeLong(offsets[4], object.estimatedEffortHours);
  writer.writeStringList(offsets[5], object.milestoneCompletionKeys);
  writer.writeBoolList(offsets[6], object.milestoneCompletionValues);
  writer.writeStringList(offsets[7], object.milestones);
  writer.writeString(offsets[8], object.nodeId);
  writer.writeStringList(offsets[9], object.prerequisiteIds);
  writer.writeLong(offsets[10], object.refinedEffortHours);
  writer.writeObjectList<LearningResourceIsar>(
    offsets[11],
    allOffsets,
    LearningResourceIsarSchema.serialize,
    object.resources,
  );
  writer.writeDateTime(offsets[12], object.scheduledEndDate);
  writer.writeDateTime(offsets[13], object.scheduledStartDate);
  writer.writeStringList(offsets[14], object.skillTags);
  writer.writeDateTime(offsets[15], object.startedAt);
  writer.writeString(offsets[16], object.status);
  writer.writeStringList(offsets[17], object.taskCompletionKeys);
  writer.writeBoolList(offsets[18], object.taskCompletionValues);
  writer.writeStringList(offsets[19], object.tasks);
  writer.writeString(offsets[20], object.title);
  writer.writeString(offsets[21], object.whyThisMatters);
}

RoadmapNodeIsar _roadmapNodeIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoadmapNodeIsar();
  object.briefDescription = reader.readStringOrNull(offsets[0]);
  object.completedAt = reader.readDateTimeOrNull(offsets[1]);
  object.deepDetail = reader.readStringOrNull(offsets[2]);
  object.estimatedDuration = reader.readStringOrNull(offsets[3]);
  object.estimatedEffortHours = reader.readLongOrNull(offsets[4]);
  object.milestoneCompletionKeys = reader.readStringList(offsets[5]);
  object.milestoneCompletionValues = reader.readBoolList(offsets[6]);
  object.milestones = reader.readStringList(offsets[7]);
  object.nodeId = reader.readStringOrNull(offsets[8]);
  object.prerequisiteIds = reader.readStringList(offsets[9]);
  object.refinedEffortHours = reader.readLongOrNull(offsets[10]);
  object.resources = reader.readObjectList<LearningResourceIsar>(
    offsets[11],
    LearningResourceIsarSchema.deserialize,
    allOffsets,
    LearningResourceIsar(),
  );
  object.scheduledEndDate = reader.readDateTimeOrNull(offsets[12]);
  object.scheduledStartDate = reader.readDateTimeOrNull(offsets[13]);
  object.skillTags = reader.readStringList(offsets[14]);
  object.startedAt = reader.readDateTimeOrNull(offsets[15]);
  object.status = reader.readStringOrNull(offsets[16]);
  object.taskCompletionKeys = reader.readStringList(offsets[17]);
  object.taskCompletionValues = reader.readBoolList(offsets[18]);
  object.tasks = reader.readStringList(offsets[19]);
  object.title = reader.readStringOrNull(offsets[20]);
  object.whyThisMatters = reader.readStringOrNull(offsets[21]);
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
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    case 5:
      return (reader.readStringList(offset)) as P;
    case 6:
      return (reader.readBoolList(offset)) as P;
    case 7:
      return (reader.readStringList(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readStringList(offset)) as P;
    case 10:
      return (reader.readLongOrNull(offset)) as P;
    case 11:
      return (reader.readObjectList<LearningResourceIsar>(
        offset,
        LearningResourceIsarSchema.deserialize,
        allOffsets,
        LearningResourceIsar(),
      )) as P;
    case 12:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 13:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 14:
      return (reader.readStringList(offset)) as P;
    case 15:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 16:
      return (reader.readStringOrNull(offset)) as P;
    case 17:
      return (reader.readStringList(offset)) as P;
    case 18:
      return (reader.readBoolList(offset)) as P;
    case 19:
      return (reader.readStringList(offset)) as P;
    case 20:
      return (reader.readStringOrNull(offset)) as P;
    case 21:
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
      completedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'completedAt',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      completedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'completedAt',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      completedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'completedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      completedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'completedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      completedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'completedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      completedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'completedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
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
      estimatedEffortHoursIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'estimatedEffortHours',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedEffortHoursIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'estimatedEffortHours',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedEffortHoursEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedEffortHours',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedEffortHoursGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estimatedEffortHours',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedEffortHoursLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estimatedEffortHours',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      estimatedEffortHoursBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estimatedEffortHours',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'milestoneCompletionKeys',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'milestoneCompletionKeys',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestoneCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'milestoneCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'milestoneCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'milestoneCompletionKeys',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'milestoneCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'milestoneCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'milestoneCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'milestoneCompletionKeys',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestoneCompletionKeys',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'milestoneCompletionKeys',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionKeys',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionKeys',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionKeys',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionKeys',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionKeys',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionKeysLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionKeys',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'milestoneCompletionValues',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'milestoneCompletionValues',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesElementEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestoneCompletionValues',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionValues',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionValues',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionValues',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionValues',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionValues',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestoneCompletionValuesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestoneCompletionValues',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'milestones',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'milestones',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestones',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'milestones',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'milestones',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'milestones',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'milestones',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'milestones',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'milestones',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'milestones',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'milestones',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'milestones',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestones',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestones',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestones',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestones',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestones',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      milestonesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'milestones',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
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
      refinedEffortHoursIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'refinedEffortHours',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      refinedEffortHoursIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'refinedEffortHours',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      refinedEffortHoursEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'refinedEffortHours',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      refinedEffortHoursGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'refinedEffortHours',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      refinedEffortHoursLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'refinedEffortHours',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      refinedEffortHoursBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'refinedEffortHours',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'resources',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'resources',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'resources',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'resources',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'resources',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'resources',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'resources',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'resources',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledEndDateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'scheduledEndDate',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledEndDateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'scheduledEndDate',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledEndDateEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'scheduledEndDate',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledEndDateGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'scheduledEndDate',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledEndDateLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'scheduledEndDate',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledEndDateBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'scheduledEndDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledStartDateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'scheduledStartDate',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledStartDateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'scheduledStartDate',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledStartDateEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'scheduledStartDate',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledStartDateGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'scheduledStartDate',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledStartDateLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'scheduledStartDate',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      scheduledStartDateBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'scheduledStartDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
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
      startedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'startedAt',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      startedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'startedAt',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      startedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      startedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      startedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      startedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'status',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'status',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'taskCompletionKeys',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'taskCompletionKeys',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'taskCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'taskCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'taskCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'taskCompletionKeys',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'taskCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'taskCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'taskCompletionKeys',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'taskCompletionKeys',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'taskCompletionKeys',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'taskCompletionKeys',
        value: '',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionKeys',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionKeys',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionKeys',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionKeys',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionKeys',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionKeysLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionKeys',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'taskCompletionValues',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'taskCompletionValues',
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesElementEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'taskCompletionValues',
        value: value,
      ));
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionValues',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionValues',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionValues',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionValues',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionValues',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      taskCompletionValuesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'taskCompletionValues',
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
    on QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QFilterCondition> {
  QueryBuilder<RoadmapNodeIsar, RoadmapNodeIsar, QAfterFilterCondition>
      resourcesElement(FilterQuery<LearningResourceIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'resources');
    });
  }
}
