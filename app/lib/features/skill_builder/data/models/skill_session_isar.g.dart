// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_session_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSkillSessionIsarCollection on Isar {
  IsarCollection<SkillSessionIsar> get skillSessionIsars => this.collection();
}

const SkillSessionIsarSchema = CollectionSchema(
  name: r'SkillSessionIsar',
  id: -3788629555984318846,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'experienceLevel': PropertySchema(
      id: 1,
      name: r'experienceLevel',
      type: IsarType.string,
    ),
    r'roadmap': PropertySchema(
      id: 2,
      name: r'roadmap',
      type: IsarType.object,
      target: r'SkillRoadmapIsar',
    ),
    r'sessionId': PropertySchema(
      id: 3,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'targetRole': PropertySchema(
      id: 4,
      name: r'targetRole',
      type: IsarType.string,
    ),
    r'title': PropertySchema(
      id: 5,
      name: r'title',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 6,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
    r'webSearchEnabled': PropertySchema(
      id: 7,
      name: r'webSearchEnabled',
      type: IsarType.bool,
    ),
    r'weeklyHourBudget': PropertySchema(
      id: 8,
      name: r'weeklyHourBudget',
      type: IsarType.long,
    )
  },
  estimateSize: _skillSessionIsarEstimateSize,
  serialize: _skillSessionIsarSerialize,
  deserialize: _skillSessionIsarDeserialize,
  deserializeProp: _skillSessionIsarDeserializeProp,
  idName: r'id',
  indexes: {
    r'sessionId': IndexSchema(
      id: 6949518585047923839,
      name: r'sessionId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'sessionId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {
    r'SkillRoadmapIsar': SkillRoadmapIsarSchema,
    r'SkillNodeIsar': SkillNodeIsarSchema,
    r'SkillResourceIsar': SkillResourceIsarSchema,
    r'SkillQuizQuestionIsar': SkillQuizQuestionIsarSchema
  },
  getId: _skillSessionIsarGetId,
  getLinks: _skillSessionIsarGetLinks,
  attach: _skillSessionIsarAttach,
  version: '3.1.0+1',
);

int _skillSessionIsarEstimateSize(
  SkillSessionIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.experienceLevel;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.roadmap;
    if (value != null) {
      bytesCount += 3 +
          SkillRoadmapIsarSchema.estimateSize(
              value, allOffsets[SkillRoadmapIsar]!, allOffsets);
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
    final value = object.title;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _skillSessionIsarSerialize(
  SkillSessionIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeString(offsets[1], object.experienceLevel);
  writer.writeObject<SkillRoadmapIsar>(
    offsets[2],
    allOffsets,
    SkillRoadmapIsarSchema.serialize,
    object.roadmap,
  );
  writer.writeString(offsets[3], object.sessionId);
  writer.writeString(offsets[4], object.targetRole);
  writer.writeString(offsets[5], object.title);
  writer.writeDateTime(offsets[6], object.updatedAt);
  writer.writeBool(offsets[7], object.webSearchEnabled);
  writer.writeLong(offsets[8], object.weeklyHourBudget);
}

SkillSessionIsar _skillSessionIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SkillSessionIsar();
  object.createdAt = reader.readDateTimeOrNull(offsets[0]);
  object.experienceLevel = reader.readStringOrNull(offsets[1]);
  object.id = id;
  object.roadmap = reader.readObjectOrNull<SkillRoadmapIsar>(
    offsets[2],
    SkillRoadmapIsarSchema.deserialize,
    allOffsets,
  );
  object.sessionId = reader.readStringOrNull(offsets[3]);
  object.targetRole = reader.readStringOrNull(offsets[4]);
  object.title = reader.readStringOrNull(offsets[5]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[6]);
  object.webSearchEnabled = reader.readBoolOrNull(offsets[7]);
  object.weeklyHourBudget = reader.readLongOrNull(offsets[8]);
  return object;
}

P _skillSessionIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readObjectOrNull<SkillRoadmapIsar>(
        offset,
        SkillRoadmapIsarSchema.deserialize,
        allOffsets,
      )) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 7:
      return (reader.readBoolOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _skillSessionIsarGetId(SkillSessionIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _skillSessionIsarGetLinks(SkillSessionIsar object) {
  return [];
}

void _skillSessionIsarAttach(
    IsarCollection<dynamic> col, Id id, SkillSessionIsar object) {
  object.id = id;
}

extension SkillSessionIsarByIndex on IsarCollection<SkillSessionIsar> {
  Future<SkillSessionIsar?> getBySessionId(String? sessionId) {
    return getByIndex(r'sessionId', [sessionId]);
  }

  SkillSessionIsar? getBySessionIdSync(String? sessionId) {
    return getByIndexSync(r'sessionId', [sessionId]);
  }

  Future<bool> deleteBySessionId(String? sessionId) {
    return deleteByIndex(r'sessionId', [sessionId]);
  }

  bool deleteBySessionIdSync(String? sessionId) {
    return deleteByIndexSync(r'sessionId', [sessionId]);
  }

  Future<List<SkillSessionIsar?>> getAllBySessionId(
      List<String?> sessionIdValues) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'sessionId', values);
  }

  List<SkillSessionIsar?> getAllBySessionIdSync(List<String?> sessionIdValues) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'sessionId', values);
  }

  Future<int> deleteAllBySessionId(List<String?> sessionIdValues) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'sessionId', values);
  }

  int deleteAllBySessionIdSync(List<String?> sessionIdValues) {
    final values = sessionIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'sessionId', values);
  }

  Future<Id> putBySessionId(SkillSessionIsar object) {
    return putByIndex(r'sessionId', object);
  }

  Id putBySessionIdSync(SkillSessionIsar object, {bool saveLinks = true}) {
    return putByIndexSync(r'sessionId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllBySessionId(List<SkillSessionIsar> objects) {
    return putAllByIndex(r'sessionId', objects);
  }

  List<Id> putAllBySessionIdSync(List<SkillSessionIsar> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'sessionId', objects, saveLinks: saveLinks);
  }
}

extension SkillSessionIsarQueryWhereSort
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QWhere> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SkillSessionIsarQueryWhere
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QWhereClause> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      idNotEqualTo(Id id) {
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause> idBetween(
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      sessionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [null],
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      sessionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'sessionId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      sessionIdEqualTo(String? sessionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [sessionId],
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterWhereClause>
      sessionIdNotEqualTo(String? sessionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [],
              upper: [sessionId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [sessionId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [sessionId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sessionId',
              lower: [],
              upper: [sessionId],
              includeUpper: false,
            ));
      }
    });
  }
}

extension SkillSessionIsarQueryFilter
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QFilterCondition> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      createdAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdAt',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      createdAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdAt',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      createdAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'experienceLevel',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'experienceLevel',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'experienceLevel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'experienceLevel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'experienceLevel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'experienceLevel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'experienceLevel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'experienceLevel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'experienceLevel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'experienceLevel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'experienceLevel',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      experienceLevelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'experienceLevel',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      idBetween(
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      roadmapIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'roadmap',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      roadmapIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'roadmap',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      sessionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sessionId',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      sessionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sessionId',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      sessionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      sessionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sessionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      targetRoleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetRole',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      targetRoleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetRole',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      targetRoleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'targetRole',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      targetRoleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'targetRole',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      targetRoleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetRole',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      targetRoleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'targetRole',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      titleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      titleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'title',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      updatedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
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

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      webSearchEnabledIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'webSearchEnabled',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      webSearchEnabledIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'webSearchEnabled',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      webSearchEnabledEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'webSearchEnabled',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      weeklyHourBudgetIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'weeklyHourBudget',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      weeklyHourBudgetIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'weeklyHourBudget',
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      weeklyHourBudgetEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weeklyHourBudget',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      weeklyHourBudgetGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'weeklyHourBudget',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      weeklyHourBudgetLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'weeklyHourBudget',
        value: value,
      ));
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      weeklyHourBudgetBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'weeklyHourBudget',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SkillSessionIsarQueryObject
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QFilterCondition> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterFilterCondition>
      roadmap(FilterQuery<SkillRoadmapIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'roadmap');
    });
  }
}

extension SkillSessionIsarQueryLinks
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QFilterCondition> {}

extension SkillSessionIsarQuerySortBy
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QSortBy> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByExperienceLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'experienceLevel', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByExperienceLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'experienceLevel', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByTargetRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByTargetRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByWebSearchEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'webSearchEnabled', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByWebSearchEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'webSearchEnabled', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByWeeklyHourBudget() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyHourBudget', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      sortByWeeklyHourBudgetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyHourBudget', Sort.desc);
    });
  }
}

extension SkillSessionIsarQuerySortThenBy
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QSortThenBy> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByExperienceLevel() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'experienceLevel', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByExperienceLevelDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'experienceLevel', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByTargetRole() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByTargetRoleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetRole', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByWebSearchEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'webSearchEnabled', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByWebSearchEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'webSearchEnabled', Sort.desc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByWeeklyHourBudget() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyHourBudget', Sort.asc);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QAfterSortBy>
      thenByWeeklyHourBudgetDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'weeklyHourBudget', Sort.desc);
    });
  }
}

extension SkillSessionIsarQueryWhereDistinct
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct> {
  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctByExperienceLevel({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'experienceLevel',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctBySessionId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctByTargetRole({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetRole', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct> distinctByTitle(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctByWebSearchEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'webSearchEnabled');
    });
  }

  QueryBuilder<SkillSessionIsar, SkillSessionIsar, QDistinct>
      distinctByWeeklyHourBudget() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'weeklyHourBudget');
    });
  }
}

extension SkillSessionIsarQueryProperty
    on QueryBuilder<SkillSessionIsar, SkillSessionIsar, QQueryProperty> {
  QueryBuilder<SkillSessionIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SkillSessionIsar, DateTime?, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<SkillSessionIsar, String?, QQueryOperations>
      experienceLevelProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'experienceLevel');
    });
  }

  QueryBuilder<SkillSessionIsar, SkillRoadmapIsar?, QQueryOperations>
      roadmapProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roadmap');
    });
  }

  QueryBuilder<SkillSessionIsar, String?, QQueryOperations>
      sessionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionId');
    });
  }

  QueryBuilder<SkillSessionIsar, String?, QQueryOperations>
      targetRoleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetRole');
    });
  }

  QueryBuilder<SkillSessionIsar, String?, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<SkillSessionIsar, DateTime?, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<SkillSessionIsar, bool?, QQueryOperations>
      webSearchEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'webSearchEnabled');
    });
  }

  QueryBuilder<SkillSessionIsar, int?, QQueryOperations>
      weeklyHourBudgetProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'weeklyHourBudget');
    });
  }
}
