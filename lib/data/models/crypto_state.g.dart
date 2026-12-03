// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crypto_state.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetCryptoStateCollection on Isar {
  IsarCollection<CryptoState> get cryptoStates => this.collection();
}

const CryptoStateSchema = CollectionSchema(
  name: r'CryptoState',
  id: 5228462321850011717,
  properties: {
    r'data': PropertySchema(id: 0, name: r'data', type: IsarType.longList),
    r'group': PropertySchema(id: 1, name: r'group', type: IsarType.string),
    r'handle': PropertySchema(id: 2, name: r'handle', type: IsarType.string),
  },

  estimateSize: _cryptoStateEstimateSize,
  serialize: _cryptoStateSerialize,
  deserialize: _cryptoStateDeserialize,
  deserializeProp: _cryptoStateDeserializeProp,
  idName: r'id',
  indexes: {
    r'handle': IndexSchema(
      id: -5563962949089040958,
      name: r'handle',
      unique: true,
      replace: true,
      properties: [IndexPropertySchema(name: r'handle', type: IndexType.hash, caseSensitive: true)],
    ),
    r'group': IndexSchema(
      id: -7980787437430964260,
      name: r'group',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'group', type: IndexType.hash, caseSensitive: true)],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _cryptoStateGetId,
  getLinks: _cryptoStateGetLinks,
  attach: _cryptoStateAttach,
  version: '3.4.1',
);

int _cryptoStateEstimateSize(
  CryptoState object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.data.length * 8;
  bytesCount += 3 + object.group.length * 3;
  bytesCount += 3 + object.handle.length * 3;
  return bytesCount;
}

void _cryptoStateSerialize(
  CryptoState object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLongList(offsets[0], object.data);
  writer.writeString(offsets[1], object.group);
  writer.writeString(offsets[2], object.handle);
}

CryptoState _cryptoStateDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CryptoState();
  object.data = reader.readLongList(offsets[0]) ?? [];
  object.group = reader.readString(offsets[1]);
  object.handle = reader.readString(offsets[2]);
  object.id = id;
  return object;
}

P _cryptoStateDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongList(offset) ?? []) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cryptoStateGetId(CryptoState object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cryptoStateGetLinks(CryptoState object) {
  return [];
}

void _cryptoStateAttach(IsarCollection<dynamic> col, Id id, CryptoState object) {
  object.id = id;
}

extension CryptoStateByIndex on IsarCollection<CryptoState> {
  Future<CryptoState?> getByHandle(String handle) {
    return getByIndex(r'handle', [handle]);
  }

  CryptoState? getByHandleSync(String handle) {
    return getByIndexSync(r'handle', [handle]);
  }

  Future<bool> deleteByHandle(String handle) {
    return deleteByIndex(r'handle', [handle]);
  }

  bool deleteByHandleSync(String handle) {
    return deleteByIndexSync(r'handle', [handle]);
  }

  Future<List<CryptoState?>> getAllByHandle(List<String> handleValues) {
    final values = handleValues.map((e) => [e]).toList();
    return getAllByIndex(r'handle', values);
  }

  List<CryptoState?> getAllByHandleSync(List<String> handleValues) {
    final values = handleValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'handle', values);
  }

  Future<int> deleteAllByHandle(List<String> handleValues) {
    final values = handleValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'handle', values);
  }

  int deleteAllByHandleSync(List<String> handleValues) {
    final values = handleValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'handle', values);
  }

  Future<Id> putByHandle(CryptoState object) {
    return putByIndex(r'handle', object);
  }

  Id putByHandleSync(CryptoState object, {bool saveLinks = true}) {
    return putByIndexSync(r'handle', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByHandle(List<CryptoState> objects) {
    return putAllByIndex(r'handle', objects);
  }

  List<Id> putAllByHandleSync(List<CryptoState> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'handle', objects, saveLinks: saveLinks);
  }
}

extension CryptoStateQueryWhereSort on QueryBuilder<CryptoState, CryptoState, QWhere> {
  QueryBuilder<CryptoState, CryptoState, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CryptoStateQueryWhere on QueryBuilder<CryptoState, CryptoState, QWhereClause> {
  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: false))
            .addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: false));
      } else {
        return query
            .addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: false))
            .addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: false));
      }
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> handleEqualTo(String handle) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'handle', value: [handle]));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> handleNotEqualTo(String handle) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'handle',
                lower: [],
                upper: [handle],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'handle',
                lower: [handle],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'handle',
                lower: [handle],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'handle',
                lower: [],
                upper: [handle],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> groupEqualTo(String group) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'group', value: [group]));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterWhereClause> groupNotEqualTo(String group) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'group',
                lower: [],
                upper: [group],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'group',
                lower: [group],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'group',
                lower: [group],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'group',
                lower: [],
                upper: [group],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension CryptoStateQueryFilter on QueryBuilder<CryptoState, CryptoState, QFilterCondition> {
  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'data', value: value));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'data', value: value),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'data', value: value),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'data',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'data', length, true, length, true);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'data', 0, true, 0, true);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'data', 0, false, 999999, true);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'data', 0, true, length, include);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'data', length, include, 999999, true);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> dataLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'data', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'group', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'group',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'group',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'group',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'group', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'group', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'group', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'group',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'group', value: ''));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> groupIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'group', value: ''));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'handle', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'handle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'handle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'handle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'handle', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'handle', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'handle', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'handle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'handle', value: ''));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> handleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'handle', value: ''));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension CryptoStateQueryObject on QueryBuilder<CryptoState, CryptoState, QFilterCondition> {}

extension CryptoStateQueryLinks on QueryBuilder<CryptoState, CryptoState, QFilterCondition> {}

extension CryptoStateQuerySortBy on QueryBuilder<CryptoState, CryptoState, QSortBy> {
  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> sortByGroup() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'group', Sort.asc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> sortByGroupDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'group', Sort.desc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> sortByHandle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'handle', Sort.asc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> sortByHandleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'handle', Sort.desc);
    });
  }
}

extension CryptoStateQuerySortThenBy on QueryBuilder<CryptoState, CryptoState, QSortThenBy> {
  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> thenByGroup() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'group', Sort.asc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> thenByGroupDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'group', Sort.desc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> thenByHandle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'handle', Sort.asc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> thenByHandleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'handle', Sort.desc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }
}

extension CryptoStateQueryWhereDistinct on QueryBuilder<CryptoState, CryptoState, QDistinct> {
  QueryBuilder<CryptoState, CryptoState, QDistinct> distinctByData() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'data');
    });
  }

  QueryBuilder<CryptoState, CryptoState, QDistinct> distinctByGroup({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'group', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CryptoState, CryptoState, QDistinct> distinctByHandle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'handle', caseSensitive: caseSensitive);
    });
  }
}

extension CryptoStateQueryProperty on QueryBuilder<CryptoState, CryptoState, QQueryProperty> {
  QueryBuilder<CryptoState, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CryptoState, List<int>, QQueryOperations> dataProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'data');
    });
  }

  QueryBuilder<CryptoState, String, QQueryOperations> groupProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'group');
    });
  }

  QueryBuilder<CryptoState, String, QQueryOperations> handleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'handle');
    });
  }
}
