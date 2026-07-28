// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'path_version_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPathVersionIsarCollection on Isar {
  IsarCollection<PathVersionIsar> get pathVersionIsars => this.collection();
}

const PathVersionIsarSchema = CollectionSchema(
  name: r'PathVersionIsar',
  id: -4368382016858277817,
  properties: {
    r'changeSummary': PropertySchema(
      id: 0,
      name: r'changeSummary',
      type: IsarType.string,
    ),
    r'createdAt': PropertySchema(
      id: 1,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'roadmapJson': PropertySchema(
      id: 2,
      name: r'roadmapJson',
      type: IsarType.string,
    ),
    r'sessionId': PropertySchema(
      id: 3,
      name: r'sessionId',
      type: IsarType.string,
    ),
    r'versionId': PropertySchema(
      id: 4,
      name: r'versionId',
      type: IsarType.string,
    ),
    r'versionNumber': PropertySchema(
      id: 5,
      name: r'versionNumber',
      type: IsarType.long,
    )
  },
  estimateSize: _pathVersionIsarEstimateSize,
  serialize: _pathVersionIsarSerialize,
  deserialize: _pathVersionIsarDeserialize,
  deserializeProp: _pathVersionIsarDeserializeProp,
  idName: r'id',
  indexes: {
    r'versionId': IndexSchema(
      id: -4747984966447694449,
      name: r'versionId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'versionId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'sessionId': IndexSchema(
      id: 6949518585047923839,
      name: r'sessionId',
      unique: false,
      replace: false,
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
  embeddedSchemas: {},
  getId: _pathVersionIsarGetId,
  getLinks: _pathVersionIsarGetLinks,
  attach: _pathVersionIsarAttach,
  version: '3.1.0+1',
);

int _pathVersionIsarEstimateSize(
  PathVersionIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.changeSummary;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.roadmapJson;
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
    final value = object.versionId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _pathVersionIsarSerialize(
  PathVersionIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.changeSummary);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeString(offsets[2], object.roadmapJson);
  writer.writeString(offsets[3], object.sessionId);
  writer.writeString(offsets[4], object.versionId);
  writer.writeLong(offsets[5], object.versionNumber);
}

PathVersionIsar _pathVersionIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PathVersionIsar();
  object.changeSummary = reader.readStringOrNull(offsets[0]);
  object.createdAt = reader.readDateTimeOrNull(offsets[1]);
  object.id = id;
  object.roadmapJson = reader.readStringOrNull(offsets[2]);
  object.sessionId = reader.readStringOrNull(offsets[3]);
  object.versionId = reader.readStringOrNull(offsets[4]);
  object.versionNumber = reader.readLong(offsets[5]);
  return object;
}

P _pathVersionIsarDeserializeProp<P>(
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
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _pathVersionIsarGetId(PathVersionIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _pathVersionIsarGetLinks(PathVersionIsar object) {
  return [];
}

void _pathVersionIsarAttach(
    IsarCollection<dynamic> col, Id id, PathVersionIsar object) {
  object.id = id;
}

extension PathVersionIsarByIndex on IsarCollection<PathVersionIsar> {
  Future<PathVersionIsar?> getByVersionId(String? versionId) {
    return getByIndex(r'versionId', [versionId]);
  }

  PathVersionIsar? getByVersionIdSync(String? versionId) {
    return getByIndexSync(r'versionId', [versionId]);
  }

  Future<bool> deleteByVersionId(String? versionId) {
    return deleteByIndex(r'versionId', [versionId]);
  }

  bool deleteByVersionIdSync(String? versionId) {
    return deleteByIndexSync(r'versionId', [versionId]);
  }

  Future<List<PathVersionIsar?>> getAllByVersionId(
      List<String?> versionIdValues) {
    final values = versionIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'versionId', values);
  }

  List<PathVersionIsar?> getAllByVersionIdSync(List<String?> versionIdValues) {
    final values = versionIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'versionId', values);
  }

  Future<int> deleteAllByVersionId(List<String?> versionIdValues) {
    final values = versionIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'versionId', values);
  }

  int deleteAllByVersionIdSync(List<String?> versionIdValues) {
    final values = versionIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'versionId', values);
  }

  Future<Id> putByVersionId(PathVersionIsar object) {
    return putByIndex(r'versionId', object);
  }

  Id putByVersionIdSync(PathVersionIsar object, {bool saveLinks = true}) {
    return putByIndexSync(r'versionId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByVersionId(List<PathVersionIsar> objects) {
    return putAllByIndex(r'versionId', objects);
  }

  List<Id> putAllByVersionIdSync(List<PathVersionIsar> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'versionId', objects, saveLinks: saveLinks);
  }
}

extension PathVersionIsarQueryWhereSort
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QWhere> {
  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PathVersionIsarQueryWhere
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QWhereClause> {
  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause> idBetween(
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      versionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'versionId',
        value: [null],
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      versionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'versionId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      versionIdEqualTo(String? versionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'versionId',
        value: [versionId],
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      versionIdNotEqualTo(String? versionId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'versionId',
              lower: [],
              upper: [versionId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'versionId',
              lower: [versionId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'versionId',
              lower: [versionId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'versionId',
              lower: [],
              upper: [versionId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      sessionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [null],
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
      sessionIdEqualTo(String? sessionId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sessionId',
        value: [sessionId],
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterWhereClause>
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

extension PathVersionIsarQueryFilter
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QFilterCondition> {
  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'changeSummary',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'changeSummary',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'changeSummary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'changeSummary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'changeSummary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'changeSummary',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'changeSummary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'changeSummary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'changeSummary',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'changeSummary',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'changeSummary',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      changeSummaryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'changeSummary',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      createdAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdAt',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      createdAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdAt',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      createdAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'roadmapJson',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'roadmapJson',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roadmapJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'roadmapJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'roadmapJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'roadmapJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'roadmapJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'roadmapJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'roadmapJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'roadmapJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'roadmapJson',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      roadmapJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'roadmapJson',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      sessionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sessionId',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      sessionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sessionId',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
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

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      sessionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sessionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      sessionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sessionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      sessionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      sessionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sessionId',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'versionId',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'versionId',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'versionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'versionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'versionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'versionId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'versionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'versionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'versionId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'versionId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'versionId',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'versionId',
        value: '',
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionNumberEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'versionNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionNumberGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'versionNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionNumberLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'versionNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterFilterCondition>
      versionNumberBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'versionNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PathVersionIsarQueryObject
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QFilterCondition> {}

extension PathVersionIsarQueryLinks
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QFilterCondition> {}

extension PathVersionIsarQuerySortBy
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QSortBy> {
  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByChangeSummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changeSummary', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByChangeSummaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changeSummary', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByRoadmapJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapJson', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByRoadmapJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapJson', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByVersionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionId', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByVersionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionId', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByVersionNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionNumber', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      sortByVersionNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionNumber', Sort.desc);
    });
  }
}

extension PathVersionIsarQuerySortThenBy
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QSortThenBy> {
  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByChangeSummary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changeSummary', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByChangeSummaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'changeSummary', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByRoadmapJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapJson', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByRoadmapJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roadmapJson', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenBySessionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenBySessionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sessionId', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByVersionId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionId', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByVersionIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionId', Sort.desc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByVersionNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionNumber', Sort.asc);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QAfterSortBy>
      thenByVersionNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'versionNumber', Sort.desc);
    });
  }
}

extension PathVersionIsarQueryWhereDistinct
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct> {
  QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct>
      distinctByChangeSummary({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'changeSummary',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct>
      distinctByRoadmapJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roadmapJson', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct> distinctBySessionId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sessionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct> distinctByVersionId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'versionId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PathVersionIsar, PathVersionIsar, QDistinct>
      distinctByVersionNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'versionNumber');
    });
  }
}

extension PathVersionIsarQueryProperty
    on QueryBuilder<PathVersionIsar, PathVersionIsar, QQueryProperty> {
  QueryBuilder<PathVersionIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PathVersionIsar, String?, QQueryOperations>
      changeSummaryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'changeSummary');
    });
  }

  QueryBuilder<PathVersionIsar, DateTime?, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<PathVersionIsar, String?, QQueryOperations>
      roadmapJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roadmapJson');
    });
  }

  QueryBuilder<PathVersionIsar, String?, QQueryOperations> sessionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sessionId');
    });
  }

  QueryBuilder<PathVersionIsar, String?, QQueryOperations> versionIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'versionId');
    });
  }

  QueryBuilder<PathVersionIsar, int, QQueryOperations> versionNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'versionNumber');
    });
  }
}
