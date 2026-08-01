// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_node_isar.dart';

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const SkillNodeIsarSchema = Schema(
  name: r'SkillNodeIsar',
  id: -8243325252567488533,
  properties: {
    r'description': PropertySchema(
      id: 0,
      name: r'description',
      type: IsarType.string,
    ),
    r'estimatedHours': PropertySchema(
      id: 1,
      name: r'estimatedHours',
      type: IsarType.long,
    ),
    r'keyTopics': PropertySchema(
      id: 2,
      name: r'keyTopics',
      type: IsarType.stringList,
    ),
    r'nodeId': PropertySchema(
      id: 3,
      name: r'nodeId',
      type: IsarType.string,
    ),
    r'prerequisiteIds': PropertySchema(
      id: 4,
      name: r'prerequisiteIds',
      type: IsarType.stringList,
    ),
    r'quizQuestions': PropertySchema(
      id: 5,
      name: r'quizQuestions',
      type: IsarType.objectList,
      target: r'SkillQuizQuestionIsar',
    ),
    r'resources': PropertySchema(
      id: 6,
      name: r'resources',
      type: IsarType.objectList,
      target: r'SkillResourceIsar',
    ),
    r'state': PropertySchema(
      id: 7,
      name: r'state',
      type: IsarType.string,
    ),
    r'title': PropertySchema(
      id: 8,
      name: r'title',
      type: IsarType.string,
    )
  },
  estimateSize: _skillNodeIsarEstimateSize,
  serialize: _skillNodeIsarSerialize,
  deserialize: _skillNodeIsarDeserialize,
  deserializeProp: _skillNodeIsarDeserializeProp,
);

int _skillNodeIsarEstimateSize(
  SkillNodeIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.description;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.keyTopics;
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
    final list = object.quizQuestions;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        final offsets = allOffsets[SkillQuizQuestionIsar]!;
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += SkillQuizQuestionIsarSchema.estimateSize(
              value, offsets, allOffsets);
        }
      }
    }
  }
  {
    final list = object.resources;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        final offsets = allOffsets[SkillResourceIsar]!;
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount +=
              SkillResourceIsarSchema.estimateSize(value, offsets, allOffsets);
        }
      }
    }
  }
  {
    final value = object.state;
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

void _skillNodeIsarSerialize(
  SkillNodeIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.description);
  writer.writeLong(offsets[1], object.estimatedHours);
  writer.writeStringList(offsets[2], object.keyTopics);
  writer.writeString(offsets[3], object.nodeId);
  writer.writeStringList(offsets[4], object.prerequisiteIds);
  writer.writeObjectList<SkillQuizQuestionIsar>(
    offsets[5],
    allOffsets,
    SkillQuizQuestionIsarSchema.serialize,
    object.quizQuestions,
  );
  writer.writeObjectList<SkillResourceIsar>(
    offsets[6],
    allOffsets,
    SkillResourceIsarSchema.serialize,
    object.resources,
  );
  writer.writeString(offsets[7], object.state);
  writer.writeString(offsets[8], object.title);
}

SkillNodeIsar _skillNodeIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillNodeIsar();
  object.description = reader.readStringOrNull(offsets[0]);
  object.estimatedHours = reader.readLongOrNull(offsets[1]);
  object.keyTopics = reader.readStringList(offsets[2]);
  object.nodeId = reader.readStringOrNull(offsets[3]);
  object.prerequisiteIds = reader.readStringList(offsets[4]);
  object.quizQuestions = reader.readObjectList<SkillQuizQuestionIsar>(
    offsets[5],
    SkillQuizQuestionIsarSchema.deserialize,
    allOffsets,
    SkillQuizQuestionIsar(),
  );
  object.resources = reader.readObjectList<SkillResourceIsar>(
    offsets[6],
    SkillResourceIsarSchema.deserialize,
    allOffsets,
    SkillResourceIsar(),
  );
  object.state = reader.readStringOrNull(offsets[7]);
  object.title = reader.readStringOrNull(offsets[8]);
  return object;
}

P _skillNodeIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readStringList(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringList(offset)) as P;
    case 5:
      return (reader.readObjectList<SkillQuizQuestionIsar>(
        offset,
        SkillQuizQuestionIsarSchema.deserialize,
        allOffsets,
        SkillQuizQuestionIsar(),
      )) as P;
    case 6:
      return (reader.readObjectList<SkillResourceIsar>(
        offset,
        SkillResourceIsarSchema.deserialize,
        allOffsets,
        SkillResourceIsar(),
      )) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension SkillNodeIsarQueryFilter
    on QueryBuilder<SkillNodeIsar, SkillNodeIsar, QFilterCondition> {
  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'description',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'description',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'description',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'description',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'description',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      descriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'description',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      estimatedHoursIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'estimatedHours',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      estimatedHoursIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'estimatedHours',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      estimatedHoursEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'estimatedHours',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      estimatedHoursGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'estimatedHours',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      estimatedHoursLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'estimatedHours',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      estimatedHoursBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'estimatedHours',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'keyTopics',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'keyTopics',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'keyTopics',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'keyTopics',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'keyTopics',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'keyTopics',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'keyTopics',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'keyTopics',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'keyTopics',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'keyTopics',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'keyTopics',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'keyTopics',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keyTopics',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keyTopics',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keyTopics',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keyTopics',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keyTopics',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      keyTopicsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'keyTopics',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      nodeIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'nodeId',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      nodeIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'nodeId',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      nodeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'nodeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      nodeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'nodeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      nodeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'nodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      nodeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'nodeId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      prerequisiteIdsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'prerequisiteIds',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      prerequisiteIdsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'prerequisiteIds',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'prerequisiteIds',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      prerequisiteIdsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'prerequisiteIds',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'quizQuestions',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'quizQuestions',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'quizQuestions',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'quizQuestions',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'quizQuestions',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'quizQuestions',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'quizQuestions',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'quizQuestions',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      resourcesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'resources',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      resourcesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'resources',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'state',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'state',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'state',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'state',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'state',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'state',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'state',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'state',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'state',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'state',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'state',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      stateIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'state',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      titleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      titleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }
}

extension SkillNodeIsarQueryObject
    on QueryBuilder<SkillNodeIsar, SkillNodeIsar, QFilterCondition> {
  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      quizQuestionsElement(FilterQuery<SkillQuizQuestionIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'quizQuestions');
    });
  }

  QueryBuilder<SkillNodeIsar, SkillNodeIsar, QAfterFilterCondition>
      resourcesElement(FilterQuery<SkillResourceIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'resources');
    });
  }
}
