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
    r'generatedForRole': PropertySchema(
      id: 0,
      name: r'generatedForRole',
      type: IsarType.string,
    ),
    r'nodes': PropertySchema(
      id: 1,
      name: r'nodes',
      type: IsarType.objectList,
      target: r'RoadmapNodeIsar',
    ),
    r'roadmapId': PropertySchema(
      id: 2,
      name: r'roadmapId',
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
  embeddedSchemas: {r'RoadmapNodeIsar': RoadmapNodeIsarSchema},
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
    final value = object.generatedForRole;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.nodes;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        final offsets = allOffsets[RoadmapNodeIsar]!;
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount +=
              RoadmapNodeIsarSchema.estimateSize(value, offsets, allOffsets);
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
  return bytesCount;
}

void _roadmapIsarSerialize(
  RoadmapIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.generatedForRole);
  writer.writeObjectList<RoadmapNodeIsar>(
    offsets[1],
    allOffsets,
    RoadmapNodeIsarSchema.serialize,
    object.nodes,
  );
  writer.writeString(offsets[2], object.roadmapId);
}

RoadmapIsar _roadmapIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoadmapIsar();
  object.generatedForRole = reader.readStringOrNull(offsets[0]);
  object.id = id;
  object.nodes = reader.readObjectList<RoadmapNodeIsar>(
    offsets[1],
    RoadmapNodeIsarSchema.deserialize,
    allOffsets,
    RoadmapNodeIsar(),
  );
  object.roadmapId = reader.readStringOrNull(offsets[2]);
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
      return (reader.readObjectList<RoadmapNodeIsar>(
        offset,
        RoadmapNodeIsarSchema.deserialize,
        allOffsets,
        RoadmapNodeIsar(),
      )) as P;
    case 2:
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

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> nodesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'nodes',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      nodesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'nodes',
      ));
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      nodesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> nodesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      nodesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      nodesLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      nodesLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition>
      nodesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'nodes',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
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
}

extension RoadmapIsarQueryObject
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QFilterCondition> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QAfterFilterCondition> nodesElement(
      FilterQuery<RoadmapNodeIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'nodes');
    });
  }
}

extension RoadmapIsarQueryLinks
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QFilterCondition> {}

extension RoadmapIsarQuerySortBy
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QSortBy> {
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
}

extension RoadmapIsarQuerySortThenBy
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QSortThenBy> {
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
}

extension RoadmapIsarQueryWhereDistinct
    on QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> {
  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByGeneratedForRole(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'generatedForRole',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoadmapIsar, RoadmapIsar, QDistinct> distinctByRoadmapId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roadmapId', caseSensitive: caseSensitive);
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
      generatedForRoleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'generatedForRole');
    });
  }

  QueryBuilder<RoadmapIsar, List<RoadmapNodeIsar>?, QQueryOperations>
      nodesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'nodes');
    });
  }

  QueryBuilder<RoadmapIsar, String?, QQueryOperations> roadmapIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roadmapId');
    });
  }
}
