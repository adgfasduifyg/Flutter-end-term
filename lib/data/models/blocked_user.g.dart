// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_user.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetBlockedUserCollection on Isar {
  IsarCollection<BlockedUser> get blockedUsers => this.collection();
}

const BlockedUserSchema = CollectionSchema(
  name: r'BlockedUser',
  id: 6978690186555197398,
  properties: {
    r'blockedAt': PropertySchema(id: 0, name: r'blockedAt', type: IsarType.dateTime),
    r'name': PropertySchema(id: 1, name: r'name', type: IsarType.string),
    r'pubkey': PropertySchema(id: 2, name: r'pubkey', type: IsarType.string),
    r'sealedCipher': PropertySchema(id: 3, name: r'sealedCipher', type: IsarType.byteList),
  },

  estimateSize: _blockedUserEstimateSize,
  serialize: _blockedUserSerialize,
  deserialize: _blockedUserDeserialize,
  deserializeProp: _blockedUserDeserializeProp,
  idName: r'id',
  indexes: {
    r'pubkey': IndexSchema(
      id: -5440107494565194882,
      name: r'pubkey',
      unique: true,
      replace: false,
      properties: [IndexPropertySchema(name: r'pubkey', type: IndexType.hash, caseSensitive: true)],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _blockedUserGetId,
  getLinks: _blockedUserGetLinks,
  attach: _blockedUserAttach,
  version: '3.4.1',
);

int _blockedUserEstimateSize(
  BlockedUser object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.legacyName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.pubkeyIndex.length * 3;
  {
    final value = object.sealedCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  return bytesCount;
}

void _blockedUserSerialize(
  BlockedUser object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.blockedAt);
  writer.writeString(offsets[1], object.legacyName);
  writer.writeString(offsets[2], object.pubkeyIndex);
  writer.writeByteList(offsets[3], object.sealedCipher);
}

BlockedUser _blockedUserDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = BlockedUser();
  object.blockedAt = reader.readDateTime(offsets[0]);
  object.id = id;
  object.legacyName = reader.readStringOrNull(offsets[1]);
  object.pubkeyIndex = reader.readString(offsets[2]);
  object.sealedCipher = reader.readByteList(offsets[3]);
  return object;
}

P _blockedUserDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readByteList(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _blockedUserGetId(BlockedUser object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _blockedUserGetLinks(BlockedUser object) {
  return [];
}

void _blockedUserAttach(IsarCollection<dynamic> col, Id id, BlockedUser object) {
  object.id = id;
}

extension BlockedUserByIndex on IsarCollection<BlockedUser> {
  Future<BlockedUser?> getByPubkeyIndex(String pubkeyIndex) {
    return getByIndex(r'pubkey', [pubkeyIndex]);
  }

  BlockedUser? getByPubkeyIndexSync(String pubkeyIndex) {
    return getByIndexSync(r'pubkey', [pubkeyIndex]);
  }

  Future<bool> deleteByPubkeyIndex(String pubkeyIndex) {
    return deleteByIndex(r'pubkey', [pubkeyIndex]);
  }

  bool deleteByPubkeyIndexSync(String pubkeyIndex) {
    return deleteByIndexSync(r'pubkey', [pubkeyIndex]);
  }

  Future<List<BlockedUser?>> getAllByPubkeyIndex(List<String> pubkeyIndexValues) {
    final values = pubkeyIndexValues.map((e) => [e]).toList();
    return getAllByIndex(r'pubkey', values);
  }

  List<BlockedUser?> getAllByPubkeyIndexSync(List<String> pubkeyIndexValues) {
    final values = pubkeyIndexValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'pubkey', values);
  }

  Future<int> deleteAllByPubkeyIndex(List<String> pubkeyIndexValues) {
    final values = pubkeyIndexValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'pubkey', values);
  }

  int deleteAllByPubkeyIndexSync(List<String> pubkeyIndexValues) {
    final values = pubkeyIndexValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'pubkey', values);
  }

  Future<Id> putByPubkeyIndex(BlockedUser object) {
    return putByIndex(r'pubkey', object);
  }

  Id putByPubkeyIndexSync(BlockedUser object, {bool saveLinks = true}) {
    return putByIndexSync(r'pubkey', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByPubkeyIndex(List<BlockedUser> objects) {
    return putAllByIndex(r'pubkey', objects);
  }

  List<Id> putAllByPubkeyIndexSync(List<BlockedUser> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'pubkey', objects, saveLinks: saveLinks);
  }
}

extension BlockedUserQueryWhereSort on QueryBuilder<BlockedUser, BlockedUser, QWhere> {
  QueryBuilder<BlockedUser, BlockedUser, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension BlockedUserQueryWhere on QueryBuilder<BlockedUser, BlockedUser, QWhereClause> {
  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> idBetween(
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

  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> pubkeyIndexEqualTo(String pubkeyIndex) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'pubkey', value: [pubkeyIndex]),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterWhereClause> pubkeyIndexNotEqualTo(
    String pubkeyIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'pubkey',
                lower: [],
                upper: [pubkeyIndex],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'pubkey',
                lower: [pubkeyIndex],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'pubkey',
                lower: [pubkeyIndex],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'pubkey',
                lower: [],
                upper: [pubkeyIndex],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension BlockedUserQueryFilter on QueryBuilder<BlockedUser, BlockedUser, QFilterCondition> {
  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> blockedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'blockedAt', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> blockedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'blockedAt', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> blockedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'blockedAt', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> blockedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'blockedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> idBetween(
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

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'name'));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'name'));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'name',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'name',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'name', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'name', value: ''));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> legacyNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'name', value: ''));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'pubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'pubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'pubkey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'pubkey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> pubkeyIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sealedCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, true, length, true);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, length, include);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterFilterCondition> sealedCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', lower, includeLower, upper, includeUpper);
    });
  }
}

extension BlockedUserQueryObject on QueryBuilder<BlockedUser, BlockedUser, QFilterCondition> {}

extension BlockedUserQueryLinks on QueryBuilder<BlockedUser, BlockedUser, QFilterCondition> {}

extension BlockedUserQuerySortBy on QueryBuilder<BlockedUser, BlockedUser, QSortBy> {
  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> sortByBlockedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blockedAt', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> sortByBlockedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blockedAt', Sort.desc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> sortByLegacyName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> sortByLegacyNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> sortByPubkeyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> sortByPubkeyIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.desc);
    });
  }
}

extension BlockedUserQuerySortThenBy on QueryBuilder<BlockedUser, BlockedUser, QSortThenBy> {
  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByBlockedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blockedAt', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByBlockedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'blockedAt', Sort.desc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByLegacyName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByLegacyNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByPubkeyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.asc);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QAfterSortBy> thenByPubkeyIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.desc);
    });
  }
}

extension BlockedUserQueryWhereDistinct on QueryBuilder<BlockedUser, BlockedUser, QDistinct> {
  QueryBuilder<BlockedUser, BlockedUser, QDistinct> distinctByBlockedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'blockedAt');
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QDistinct> distinctByLegacyName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QDistinct> distinctByPubkeyIndex({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pubkey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<BlockedUser, BlockedUser, QDistinct> distinctBySealedCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sealedCipher');
    });
  }
}

extension BlockedUserQueryProperty on QueryBuilder<BlockedUser, BlockedUser, QQueryProperty> {
  QueryBuilder<BlockedUser, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<BlockedUser, DateTime, QQueryOperations> blockedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'blockedAt');
    });
  }

  QueryBuilder<BlockedUser, String?, QQueryOperations> legacyNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<BlockedUser, String, QQueryOperations> pubkeyIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pubkey');
    });
  }

  QueryBuilder<BlockedUser, List<int>?, QQueryOperations> sealedCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sealedCipher');
    });
  }
}
