// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetContactCollection on Isar {
  IsarCollection<Contact> get contacts => this.collection();
}

const ContactSchema = CollectionSchema(
  name: r'Contact',
  id: 342568039478732666,
  properties: {
    r'createdAt': PropertySchema(id: 0, name: r'createdAt', type: IsarType.dateTime),
    r'friendSignalAt': PropertySchema(id: 1, name: r'friendSignalAt', type: IsarType.long),
    r'friendState': PropertySchema(
      id: 2,
      name: r'friendState',
      type: IsarType.byte,
      enumMap: _ContactfriendStateEnumValueMap,
    ),
    r'inboxRelays': PropertySchema(id: 3, name: r'inboxRelays', type: IsarType.stringList),
    r'inboxRelaysFetchedAt': PropertySchema(
      id: 4,
      name: r'inboxRelaysFetchedAt',
      type: IsarType.dateTime,
    ),
    r'isBlocked': PropertySchema(id: 5, name: r'isBlocked', type: IsarType.bool),
    r'isFavorite': PropertySchema(id: 6, name: r'isFavorite', type: IsarType.bool),
    r'isVerified': PropertySchema(id: 7, name: r'isVerified', type: IsarType.bool),
    r'lastFromMe': PropertySchema(id: 8, name: r'lastFromMe', type: IsarType.bool),
    r'lastMessageAt': PropertySchema(id: 9, name: r'lastMessageAt', type: IsarType.dateTime),
    r'lastMessageId': PropertySchema(id: 10, name: r'lastMessageId', type: IsarType.string),
    r'lastPreviewCipher': PropertySchema(
      id: 11,
      name: r'lastPreviewCipher',
      type: IsarType.byteList,
    ),
    r'lastStatus': PropertySchema(
      id: 12,
      name: r'lastStatus',
      type: IsarType.byte,
      enumMap: _ContactlastStatusEnumValueMap,
    ),
    r'localName': PropertySchema(id: 13, name: r'localName', type: IsarType.string),
    r'peerNickname': PropertySchema(id: 14, name: r'peerNickname', type: IsarType.string),
    r'pubkey': PropertySchema(id: 15, name: r'pubkey', type: IsarType.string),
    r'sealedCipher': PropertySchema(id: 16, name: r'sealedCipher', type: IsarType.byteList),
    r'unreadCount': PropertySchema(id: 17, name: r'unreadCount', type: IsarType.long),
  },

  estimateSize: _contactEstimateSize,
  serialize: _contactSerialize,
  deserialize: _contactDeserialize,
  deserializeProp: _contactDeserializeProp,
  idName: r'id',
  indexes: {
    r'pubkey': IndexSchema(
      id: -5440107494565194882,
      name: r'pubkey',
      unique: true,
      replace: false,
      properties: [IndexPropertySchema(name: r'pubkey', type: IndexType.hash, caseSensitive: true)],
    ),
    r'lastMessageAt': IndexSchema(
      id: -4158431681644325911,
      name: r'lastMessageAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'lastMessageAt', type: IndexType.value, caseSensitive: false),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _contactGetId,
  getLinks: _contactGetLinks,
  attach: _contactAttach,
  version: '3.4.1',
);

int _contactEstimateSize(Contact object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.legacyInboxRelays.length * 3;
  {
    for (var i = 0; i < object.legacyInboxRelays.length; i++) {
      final value = object.legacyInboxRelays[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.legacyLastMessageId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.lastPreviewCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.legacyLocalName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.legacyPeerNickname;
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

void _contactSerialize(
  Contact object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeLong(offsets[1], object.friendSignalAt);
  writer.writeByte(offsets[2], object.friendState.index);
  writer.writeStringList(offsets[3], object.legacyInboxRelays);
  writer.writeDateTime(offsets[4], object.inboxRelaysFetchedAt);
  writer.writeBool(offsets[5], object.isBlocked);
  writer.writeBool(offsets[6], object.isFavorite);
  writer.writeBool(offsets[7], object.isVerified);
  writer.writeBool(offsets[8], object.lastFromMe);
  writer.writeDateTime(offsets[9], object.lastMessageAt);
  writer.writeString(offsets[10], object.legacyLastMessageId);
  writer.writeByteList(offsets[11], object.lastPreviewCipher);
  writer.writeByte(offsets[12], object.lastStatus.index);
  writer.writeString(offsets[13], object.legacyLocalName);
  writer.writeString(offsets[14], object.legacyPeerNickname);
  writer.writeString(offsets[15], object.pubkeyIndex);
  writer.writeByteList(offsets[16], object.sealedCipher);
  writer.writeLong(offsets[17], object.unreadCount);
}

Contact _contactDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Contact();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.friendSignalAt = reader.readLong(offsets[1]);
  object.friendState =
      _ContactfriendStateValueEnumMap[reader.readByteOrNull(offsets[2])] ?? FriendState.none;
  object.id = id;
  object.legacyInboxRelays = reader.readStringList(offsets[3]) ?? [];
  object.inboxRelaysFetchedAt = reader.readDateTimeOrNull(offsets[4]);
  object.isBlocked = reader.readBool(offsets[5]);
  object.isFavorite = reader.readBool(offsets[6]);
  object.isVerified = reader.readBool(offsets[7]);
  object.lastFromMe = reader.readBool(offsets[8]);
  object.lastMessageAt = reader.readDateTimeOrNull(offsets[9]);
  object.legacyLastMessageId = reader.readStringOrNull(offsets[10]);
  object.lastPreviewCipher = reader.readByteList(offsets[11]);
  object.lastStatus =
      _ContactlastStatusValueEnumMap[reader.readByteOrNull(offsets[12])] ?? MessageStatus.pending;
  object.legacyLocalName = reader.readStringOrNull(offsets[13]);
  object.legacyPeerNickname = reader.readStringOrNull(offsets[14]);
  object.pubkeyIndex = reader.readString(offsets[15]);
  object.sealedCipher = reader.readByteList(offsets[16]);
  object.unreadCount = reader.readLong(offsets[17]);
  return object;
}

P _contactDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (_ContactfriendStateValueEnumMap[reader.readByteOrNull(offset)] ?? FriendState.none)
          as P;
    case 3:
      return (reader.readStringList(offset) ?? []) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 5:
      return (reader.readBool(offset)) as P;
    case 6:
      return (reader.readBool(offset)) as P;
    case 7:
      return (reader.readBool(offset)) as P;
    case 8:
      return (reader.readBool(offset)) as P;
    case 9:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readByteList(offset)) as P;
    case 12:
      return (_ContactlastStatusValueEnumMap[reader.readByteOrNull(offset)] ??
              MessageStatus.pending)
          as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readStringOrNull(offset)) as P;
    case 15:
      return (reader.readString(offset)) as P;
    case 16:
      return (reader.readByteList(offset)) as P;
    case 17:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _ContactfriendStateEnumValueMap = {
  'none': 0,
  'requestSent': 1,
  'requestReceived': 2,
  'friends': 3,
};
const _ContactfriendStateValueEnumMap = {
  0: FriendState.none,
  1: FriendState.requestSent,
  2: FriendState.requestReceived,
  3: FriendState.friends,
};
const _ContactlastStatusEnumValueMap = {
  'pending': 0,
  'sent': 1,
  'legacyDelivered': 2,
  'failed': 3,
  'received': 4,
  'legacyExpired': 5,
};
const _ContactlastStatusValueEnumMap = {
  0: MessageStatus.pending,
  1: MessageStatus.sent,
  2: MessageStatus.legacyDelivered,
  3: MessageStatus.failed,
  4: MessageStatus.received,
  5: MessageStatus.legacyExpired,
};

Id _contactGetId(Contact object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _contactGetLinks(Contact object) {
  return [];
}

void _contactAttach(IsarCollection<dynamic> col, Id id, Contact object) {
  object.id = id;
}

extension ContactByIndex on IsarCollection<Contact> {
  Future<Contact?> getByPubkeyIndex(String pubkeyIndex) {
    return getByIndex(r'pubkey', [pubkeyIndex]);
  }

  Contact? getByPubkeyIndexSync(String pubkeyIndex) {
    return getByIndexSync(r'pubkey', [pubkeyIndex]);
  }

  Future<bool> deleteByPubkeyIndex(String pubkeyIndex) {
    return deleteByIndex(r'pubkey', [pubkeyIndex]);
  }

  bool deleteByPubkeyIndexSync(String pubkeyIndex) {
    return deleteByIndexSync(r'pubkey', [pubkeyIndex]);
  }

  Future<List<Contact?>> getAllByPubkeyIndex(List<String> pubkeyIndexValues) {
    final values = pubkeyIndexValues.map((e) => [e]).toList();
    return getAllByIndex(r'pubkey', values);
  }

  List<Contact?> getAllByPubkeyIndexSync(List<String> pubkeyIndexValues) {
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

  Future<Id> putByPubkeyIndex(Contact object) {
    return putByIndex(r'pubkey', object);
  }

  Id putByPubkeyIndexSync(Contact object, {bool saveLinks = true}) {
    return putByIndexSync(r'pubkey', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByPubkeyIndex(List<Contact> objects) {
    return putAllByIndex(r'pubkey', objects);
  }

  List<Id> putAllByPubkeyIndexSync(List<Contact> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'pubkey', objects, saveLinks: saveLinks);
  }
}

extension ContactQueryWhereSort on QueryBuilder<Contact, Contact, QWhere> {
  QueryBuilder<Contact, Contact, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhere> anyLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'lastMessageAt'));
    });
  }
}

extension ContactQueryWhere on QueryBuilder<Contact, Contact, QWhereClause> {
  QueryBuilder<Contact, Contact, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Contact, Contact, QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> idBetween(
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

  QueryBuilder<Contact, Contact, QAfterWhereClause> pubkeyIndexEqualTo(String pubkeyIndex) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'pubkey', value: [pubkeyIndex]),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> pubkeyIndexNotEqualTo(String pubkeyIndex) {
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

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastMessageAt', value: [null]),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtEqualTo(DateTime? lastMessageAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastMessageAt', value: [lastMessageAt]),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtNotEqualTo(
    DateTime? lastMessageAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [],
                upper: [lastMessageAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [lastMessageAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [lastMessageAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'lastMessageAt',
                lower: [],
                upper: [lastMessageAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtGreaterThan(
    DateTime? lastMessageAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [lastMessageAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtLessThan(
    DateTime? lastMessageAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [],
          upper: [lastMessageAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterWhereClause> lastMessageAtBetween(
    DateTime? lowerLastMessageAt,
    DateTime? upperLastMessageAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'lastMessageAt',
          lower: [lowerLastMessageAt],
          includeLower: includeLower,
          upper: [upperLastMessageAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ContactQueryFilter on QueryBuilder<Contact, Contact, QFilterCondition> {
  QueryBuilder<Contact, Contact, QAfterFilterCondition> createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendSignalAtEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'friendSignalAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendSignalAtGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'friendSignalAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendSignalAtLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'friendSignalAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendSignalAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'friendSignalAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendStateEqualTo(FriendState value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'friendState', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendStateGreaterThan(
    FriendState value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'friendState', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendStateLessThan(
    FriendState value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'friendState', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> friendStateBetween(
    FriendState lower,
    FriendState upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'friendState',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'inboxRelays',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'inboxRelays',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'inboxRelays',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'inboxRelays',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'inboxRelays',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'inboxRelays',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'inboxRelays',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'inboxRelays',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'inboxRelays', value: ''));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'inboxRelays', value: ''),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'inboxRelays', length, true, length, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'inboxRelays', 0, true, 0, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'inboxRelays', 0, false, 999999, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'inboxRelays', 0, true, length, include);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'inboxRelays', length, include, 999999, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyInboxRelaysLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'inboxRelays', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> inboxRelaysFetchedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'inboxRelaysFetchedAt'),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> inboxRelaysFetchedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'inboxRelaysFetchedAt'),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> inboxRelaysFetchedAtEqualTo(
    DateTime? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'inboxRelaysFetchedAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> inboxRelaysFetchedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'inboxRelaysFetchedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> inboxRelaysFetchedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'inboxRelaysFetchedAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> inboxRelaysFetchedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'inboxRelaysFetchedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> isBlockedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isBlocked', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> isFavoriteEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isFavorite', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> isVerifiedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isVerified', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastFromMeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastFromMe', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastMessageAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastMessageAt'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastMessageAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'lastMessageAt'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastMessageAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastMessageAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastMessageAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastMessageAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastMessageAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastMessageId'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'lastMessageId'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lastMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastMessageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lastMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lastMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lastMessageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lastMessageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastMessageId', value: ''),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLastMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lastMessageId', value: ''),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastPreviewCipher'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPreviewCipher'),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPreviewCipher', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastPreviewCipher', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastPreviewCipher', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastPreviewCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', length, true, length, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastPreviewCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastStatusEqualTo(MessageStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastStatus', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastStatusGreaterThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastStatus', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastStatusLessThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastStatus', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> lastStatusBetween(
    MessageStatus lower,
    MessageStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastStatus',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'localName'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'localName'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'localName', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'localName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'localName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'localName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'localName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'localName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'localName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'localName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'localName', value: ''));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyLocalNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'localName', value: ''),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'peerNickname'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'peerNickname'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'peerNickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'peerNickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'peerNickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'peerNickname',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'peerNickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'peerNickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'peerNickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'peerNickname',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'peerNickname', value: ''),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> legacyPeerNicknameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'peerNickname', value: ''),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexGreaterThan(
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

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexLessThan(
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

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexBetween(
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

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexMatches(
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

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> pubkeyIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherElementBetween(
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

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, true, length, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> sealedCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> unreadCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'unreadCount', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> unreadCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'unreadCount', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> unreadCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'unreadCount', value: value),
      );
    });
  }

  QueryBuilder<Contact, Contact, QAfterFilterCondition> unreadCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'unreadCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ContactQueryObject on QueryBuilder<Contact, Contact, QFilterCondition> {}

extension ContactQueryLinks on QueryBuilder<Contact, Contact, QFilterCondition> {}

extension ContactQuerySortBy on QueryBuilder<Contact, Contact, QSortBy> {
  QueryBuilder<Contact, Contact, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByFriendSignalAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendSignalAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByFriendSignalAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendSignalAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByFriendState() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendState', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByFriendStateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendState', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByInboxRelaysFetchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inboxRelaysFetchedAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByInboxRelaysFetchedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inboxRelaysFetchedAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByIsBlocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBlocked', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByIsBlockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBlocked', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByIsVerified() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isVerified', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByIsVerifiedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isVerified', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLastFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLastFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLastMessageAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLegacyLastMessageId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLegacyLastMessageIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLastStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLastStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLegacyLocalName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localName', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLegacyLocalNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localName', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLegacyPeerNickname() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerNickname', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByLegacyPeerNicknameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerNickname', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByPubkeyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByPubkeyIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> sortByUnreadCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.desc);
    });
  }
}

extension ContactQuerySortThenBy on QueryBuilder<Contact, Contact, QSortThenBy> {
  QueryBuilder<Contact, Contact, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByFriendSignalAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendSignalAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByFriendSignalAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendSignalAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByFriendState() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendState', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByFriendStateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'friendState', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByInboxRelaysFetchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inboxRelaysFetchedAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByInboxRelaysFetchedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inboxRelaysFetchedAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIsBlocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBlocked', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIsBlockedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isBlocked', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIsVerified() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isVerified', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByIsVerifiedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isVerified', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLastFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLastFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLastMessageAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLegacyLastMessageId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLegacyLastMessageIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLastStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLastStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLegacyLocalName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localName', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLegacyLocalNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'localName', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLegacyPeerNickname() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerNickname', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByLegacyPeerNicknameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerNickname', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByPubkeyIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByPubkeyIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pubkey', Sort.desc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.asc);
    });
  }

  QueryBuilder<Contact, Contact, QAfterSortBy> thenByUnreadCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.desc);
    });
  }
}

extension ContactQueryWhereDistinct on QueryBuilder<Contact, Contact, QDistinct> {
  QueryBuilder<Contact, Contact, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByFriendSignalAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'friendSignalAt');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByFriendState() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'friendState');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLegacyInboxRelays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'inboxRelays');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByInboxRelaysFetchedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'inboxRelaysFetchedAt');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByIsBlocked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isBlocked');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isFavorite');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByIsVerified() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isVerified');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLastFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastFromMe');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastMessageAt');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLegacyLastMessageId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastMessageId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLastPreviewCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPreviewCipher');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLastStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastStatus');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLegacyLocalName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'localName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByLegacyPeerNickname({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'peerNickname', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByPubkeyIndex({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pubkey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctBySealedCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sealedCipher');
    });
  }

  QueryBuilder<Contact, Contact, QDistinct> distinctByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'unreadCount');
    });
  }
}

extension ContactQueryProperty on QueryBuilder<Contact, Contact, QQueryProperty> {
  QueryBuilder<Contact, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Contact, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<Contact, int, QQueryOperations> friendSignalAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'friendSignalAt');
    });
  }

  QueryBuilder<Contact, FriendState, QQueryOperations> friendStateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'friendState');
    });
  }

  QueryBuilder<Contact, List<String>, QQueryOperations> legacyInboxRelaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'inboxRelays');
    });
  }

  QueryBuilder<Contact, DateTime?, QQueryOperations> inboxRelaysFetchedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'inboxRelaysFetchedAt');
    });
  }

  QueryBuilder<Contact, bool, QQueryOperations> isBlockedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isBlocked');
    });
  }

  QueryBuilder<Contact, bool, QQueryOperations> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isFavorite');
    });
  }

  QueryBuilder<Contact, bool, QQueryOperations> isVerifiedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isVerified');
    });
  }

  QueryBuilder<Contact, bool, QQueryOperations> lastFromMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastFromMe');
    });
  }

  QueryBuilder<Contact, DateTime?, QQueryOperations> lastMessageAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastMessageAt');
    });
  }

  QueryBuilder<Contact, String?, QQueryOperations> legacyLastMessageIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastMessageId');
    });
  }

  QueryBuilder<Contact, List<int>?, QQueryOperations> lastPreviewCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPreviewCipher');
    });
  }

  QueryBuilder<Contact, MessageStatus, QQueryOperations> lastStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastStatus');
    });
  }

  QueryBuilder<Contact, String?, QQueryOperations> legacyLocalNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'localName');
    });
  }

  QueryBuilder<Contact, String?, QQueryOperations> legacyPeerNicknameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'peerNickname');
    });
  }

  QueryBuilder<Contact, String, QQueryOperations> pubkeyIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pubkey');
    });
  }

  QueryBuilder<Contact, List<int>?, QQueryOperations> sealedCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sealedCipher');
    });
  }

  QueryBuilder<Contact, int, QQueryOperations> unreadCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'unreadCount');
    });
  }
}
