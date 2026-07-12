// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pacing_preferences_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPacingPreferencesIsarCollection on Isar {
  IsarCollection<PacingPreferencesIsar> get pacingPreferencesIsars =>
      this.collection();
}

const PacingPreferencesIsarSchema = CollectionSchema(
  name: r'PacingPreferencesIsar',
  id: 6544557773201849163,
  properties: {
    r'availableHoursPerWeek': PropertySchema(
      id: 0,
      name: r'availableHoursPerWeek',
      type: IsarType.long,
    ),
    r'targetDeadline': PropertySchema(
      id: 1,
      name: r'targetDeadline',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _pacingPreferencesIsarEstimateSize,
  serialize: _pacingPreferencesIsarSerialize,
  deserialize: _pacingPreferencesIsarDeserialize,
  deserializeProp: _pacingPreferencesIsarDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _pacingPreferencesIsarGetId,
  getLinks: _pacingPreferencesIsarGetLinks,
  attach: _pacingPreferencesIsarAttach,
  version: '3.1.0+1',
);

int _pacingPreferencesIsarEstimateSize(
  PacingPreferencesIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _pacingPreferencesIsarSerialize(
  PacingPreferencesIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.availableHoursPerWeek);
  writer.writeDateTime(offsets[1], object.targetDeadline);
}

PacingPreferencesIsar _pacingPreferencesIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PacingPreferencesIsar();
  object.availableHoursPerWeek = reader.readLongOrNull(offsets[0]);
  object.id = id;
  object.targetDeadline = reader.readDateTimeOrNull(offsets[1]);
  return object;
}

P _pacingPreferencesIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _pacingPreferencesIsarGetId(PacingPreferencesIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _pacingPreferencesIsarGetLinks(
    PacingPreferencesIsar object) {
  return [];
}

void _pacingPreferencesIsarAttach(
    IsarCollection<dynamic> col, Id id, PacingPreferencesIsar object) {
  object.id = id;
}

extension PacingPreferencesIsarQueryWhereSort
    on QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QWhere> {
  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PacingPreferencesIsarQueryWhere on QueryBuilder<PacingPreferencesIsar,
    PacingPreferencesIsar, QWhereClause> {
  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterWhereClause>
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

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterWhereClause>
      idBetween(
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

extension PacingPreferencesIsarQueryFilter on QueryBuilder<
    PacingPreferencesIsar, PacingPreferencesIsar, QFilterCondition> {
  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> availableHoursPerWeekIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'availableHoursPerWeek',
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> availableHoursPerWeekIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'availableHoursPerWeek',
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> availableHoursPerWeekEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'availableHoursPerWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> availableHoursPerWeekGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'availableHoursPerWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> availableHoursPerWeekLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'availableHoursPerWeek',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> availableHoursPerWeekBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'availableHoursPerWeek',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> targetDeadlineIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'targetDeadline',
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> targetDeadlineIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'targetDeadline',
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> targetDeadlineEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'targetDeadline',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> targetDeadlineGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'targetDeadline',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> targetDeadlineLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'targetDeadline',
        value: value,
      ));
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar,
      QAfterFilterCondition> targetDeadlineBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'targetDeadline',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension PacingPreferencesIsarQueryObject on QueryBuilder<
    PacingPreferencesIsar, PacingPreferencesIsar, QFilterCondition> {}

extension PacingPreferencesIsarQueryLinks on QueryBuilder<PacingPreferencesIsar,
    PacingPreferencesIsar, QFilterCondition> {}

extension PacingPreferencesIsarQuerySortBy
    on QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QSortBy> {
  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      sortByAvailableHoursPerWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'availableHoursPerWeek', Sort.asc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      sortByAvailableHoursPerWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'availableHoursPerWeek', Sort.desc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      sortByTargetDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDeadline', Sort.asc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      sortByTargetDeadlineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDeadline', Sort.desc);
    });
  }
}

extension PacingPreferencesIsarQuerySortThenBy
    on QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QSortThenBy> {
  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      thenByAvailableHoursPerWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'availableHoursPerWeek', Sort.asc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      thenByAvailableHoursPerWeekDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'availableHoursPerWeek', Sort.desc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      thenByTargetDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDeadline', Sort.asc);
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QAfterSortBy>
      thenByTargetDeadlineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'targetDeadline', Sort.desc);
    });
  }
}

extension PacingPreferencesIsarQueryWhereDistinct
    on QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QDistinct> {
  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QDistinct>
      distinctByAvailableHoursPerWeek() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'availableHoursPerWeek');
    });
  }

  QueryBuilder<PacingPreferencesIsar, PacingPreferencesIsar, QDistinct>
      distinctByTargetDeadline() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'targetDeadline');
    });
  }
}

extension PacingPreferencesIsarQueryProperty on QueryBuilder<
    PacingPreferencesIsar, PacingPreferencesIsar, QQueryProperty> {
  QueryBuilder<PacingPreferencesIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PacingPreferencesIsar, int?, QQueryOperations>
      availableHoursPerWeekProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'availableHoursPerWeek');
    });
  }

  QueryBuilder<PacingPreferencesIsar, DateTime?, QQueryOperations>
      targetDeadlineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'targetDeadline');
    });
  }
}
