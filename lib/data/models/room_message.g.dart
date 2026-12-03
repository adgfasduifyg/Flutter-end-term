// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_message.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetRoomMessageRowCollection on Isar {
  IsarCollection<RoomMessageRow> get roomMessageRows => this.collection();
}

const RoomMessageRowSchema = CollectionSchema(
  name: r'RoomMessageRow',
  id: -155070251657553892,
  properties: {
    r'contentCipher': PropertySchema(id: 0, name: r'contentCipher', type: IsarType.byteList),
    r'createdAt': PropertySchema(id: 1, name: r'createdAt', type: IsarType.dateTime),
    r'directPeer': PropertySchema(id: 2, name: r'directPeer', type: IsarType.string),
    r'fromMe': PropertySchema(id: 3, name: r'fromMe', type: IsarType.bool),
    r'messageId': PropertySchema(id: 4, name: r'messageId', type: IsarType.string),
    r'payloadCipher': PropertySchema(id: 5, name: r'payloadCipher', type: IsarType.byteList),
    r'reactionsCipher': PropertySchema(id: 6, name: r'reactionsCipher', type: IsarType.byteList),
    r'replyTo': PropertySchema(id: 7, name: r'replyTo', type: IsarType.string),
    r'roomId': PropertySchema(id: 8, name: r'roomId', type: IsarType.string),
    r'sealedCipher': PropertySchema(id: 9, name: r'sealedCipher', type: IsarType.byteList),
    r'senderPubkey': PropertySchema(id: 10, name: r'senderPubkey', type: IsarType.string),
    r'status': PropertySchema(
      id: 11,
      name: r'status',
      type: IsarType.byte,
      enumMap: _RoomMessageRowstatusEnumValueMap,
    ),
    r'storedAt': PropertySchema(id: 12, name: r'storedAt', type: IsarType.dateTime),
    r'transport': PropertySchema(id: 13, name: r'transport', type: IsarType.long),
    r'type': PropertySchema(
      id: 14,
      name: r'type',
      type: IsarType.byte,
      enumMap: _RoomMessageRowtypeEnumValueMap,
    ),
    r'wrapToKey': PropertySchema(id: 15, name: r'wrapToKey', type: IsarType.string),
  },

  estimateSize: _roomMessageRowEstimateSize,
  serialize: _roomMessageRowSerialize,
  deserialize: _roomMessageRowDeserialize,
  deserializeProp: _roomMessageRowDeserializeProp,
  idName: r'id',
  indexes: {
    r'messageId': IndexSchema(
      id: -635287409172016016,
      name: r'messageId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'messageId', type: IndexType.hash, caseSensitive: true),
      ],
    ),
    r'roomId_createdAt': IndexSchema(
      id: -107400516336176887,
      name: r'roomId_createdAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'roomId', type: IndexType.hash, caseSensitive: true),
        IndexPropertySchema(name: r'createdAt', type: IndexType.value, caseSensitive: false),
      ],
    ),
    r'status': IndexSchema(
      id: -107785170620420283,
      name: r'status',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'status', type: IndexType.value, caseSensitive: false),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _roomMessageRowGetId,
  getLinks: _roomMessageRowGetLinks,
  attach: _roomMessageRowAttach,
  version: '3.4.1',
);

int _roomMessageRowEstimateSize(
  RoomMessageRow object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.contentCipher.length;
  {
    final value = object.legacyDirectPeer;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.messageIndex.length * 3;
  {
    final value = object.payloadCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.reactionsCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.legacyReplyTo;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.roomIndex.length * 3;
  {
    final value = object.sealedCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.legacySenderPubkey;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.legacyWrapToKey;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _roomMessageRowSerialize(
  RoomMessageRow object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeByteList(offsets[0], object.contentCipher);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeString(offsets[2], object.legacyDirectPeer);
  writer.writeBool(offsets[3], object.fromMe);
  writer.writeString(offsets[4], object.messageIndex);
  writer.writeByteList(offsets[5], object.payloadCipher);
  writer.writeByteList(offsets[6], object.reactionsCipher);
  writer.writeString(offsets[7], object.legacyReplyTo);
  writer.writeString(offsets[8], object.roomIndex);
  writer.writeByteList(offsets[9], object.sealedCipher);
  writer.writeString(offsets[10], object.legacySenderPubkey);
  writer.writeByte(offsets[11], object.status.index);
  writer.writeDateTime(offsets[12], object.storedAt);
  writer.writeLong(offsets[13], object.transport);
  writer.writeByte(offsets[14], object.type.index);
  writer.writeString(offsets[15], object.legacyWrapToKey);
}

RoomMessageRow _roomMessageRowDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoomMessageRow();
  object.contentCipher = reader.readByteList(offsets[0]) ?? [];
  object.createdAt = reader.readDateTime(offsets[1]);
  object.legacyDirectPeer = reader.readStringOrNull(offsets[2]);
  object.fromMe = reader.readBool(offsets[3]);
  object.id = id;
  object.messageIndex = reader.readString(offsets[4]);
  object.payloadCipher = reader.readByteList(offsets[5]);
  object.reactionsCipher = reader.readByteList(offsets[6]);
  object.legacyReplyTo = reader.readStringOrNull(offsets[7]);
  object.roomIndex = reader.readString(offsets[8]);
  object.sealedCipher = reader.readByteList(offsets[9]);
  object.legacySenderPubkey = reader.readStringOrNull(offsets[10]);
  object.status =
      _RoomMessageRowstatusValueEnumMap[reader.readByteOrNull(offsets[11])] ??
      MessageStatus.pending;
  object.storedAt = reader.readDateTime(offsets[12]);
  object.transport = reader.readLong(offsets[13]);
  object.type =
      _RoomMessageRowtypeValueEnumMap[reader.readByteOrNull(offsets[14])] ?? RoomMessageType.text;
  object.legacyWrapToKey = reader.readStringOrNull(offsets[15]);
  return object;
}

P _roomMessageRowDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readByteList(offset) ?? []) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readBool(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readByteList(offset)) as P;
    case 6:
      return (reader.readByteList(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readByteList(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (_RoomMessageRowstatusValueEnumMap[reader.readByteOrNull(offset)] ??
              MessageStatus.pending)
          as P;
    case 12:
      return (reader.readDateTime(offset)) as P;
    case 13:
      return (reader.readLong(offset)) as P;
    case 14:
      return (_RoomMessageRowtypeValueEnumMap[reader.readByteOrNull(offset)] ??
              RoomMessageType.text)
          as P;
    case 15:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _RoomMessageRowstatusEnumValueMap = {
  'pending': 0,
  'sent': 1,
  'legacyDelivered': 2,
  'failed': 3,
  'received': 4,
  'legacyExpired': 5,
};
const _RoomMessageRowstatusValueEnumMap = {
  0: MessageStatus.pending,
  1: MessageStatus.sent,
  2: MessageStatus.legacyDelivered,
  3: MessageStatus.failed,
  4: MessageStatus.received,
  5: MessageStatus.legacyExpired,
};
const _RoomMessageRowtypeEnumValueMap = {'text': 0, 'system': 1, 'hidden': 2};
const _RoomMessageRowtypeValueEnumMap = {
  0: RoomMessageType.text,
  1: RoomMessageType.system,
  2: RoomMessageType.hidden,
};

Id _roomMessageRowGetId(RoomMessageRow object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _roomMessageRowGetLinks(RoomMessageRow object) {
  return [];
}

void _roomMessageRowAttach(IsarCollection<dynamic> col, Id id, RoomMessageRow object) {
  object.id = id;
}

extension RoomMessageRowByIndex on IsarCollection<RoomMessageRow> {
  Future<RoomMessageRow?> getByMessageIndex(String messageIndex) {
    return getByIndex(r'messageId', [messageIndex]);
  }

  RoomMessageRow? getByMessageIndexSync(String messageIndex) {
    return getByIndexSync(r'messageId', [messageIndex]);
  }

  Future<bool> deleteByMessageIndex(String messageIndex) {
    return deleteByIndex(r'messageId', [messageIndex]);
  }

  bool deleteByMessageIndexSync(String messageIndex) {
    return deleteByIndexSync(r'messageId', [messageIndex]);
  }

  Future<List<RoomMessageRow?>> getAllByMessageIndex(List<String> messageIndexValues) {
    final values = messageIndexValues.map((e) => [e]).toList();
    return getAllByIndex(r'messageId', values);
  }

  List<RoomMessageRow?> getAllByMessageIndexSync(List<String> messageIndexValues) {
    final values = messageIndexValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'messageId', values);
  }

  Future<int> deleteAllByMessageIndex(List<String> messageIndexValues) {
    final values = messageIndexValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'messageId', values);
  }

  int deleteAllByMessageIndexSync(List<String> messageIndexValues) {
    final values = messageIndexValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'messageId', values);
  }

  Future<Id> putByMessageIndex(RoomMessageRow object) {
    return putByIndex(r'messageId', object);
  }

  Id putByMessageIndexSync(RoomMessageRow object, {bool saveLinks = true}) {
    return putByIndexSync(r'messageId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMessageIndex(List<RoomMessageRow> objects) {
    return putAllByIndex(r'messageId', objects);
  }

  List<Id> putAllByMessageIndexSync(List<RoomMessageRow> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'messageId', objects, saveLinks: saveLinks);
  }
}

extension RoomMessageRowQueryWhereSort on QueryBuilder<RoomMessageRow, RoomMessageRow, QWhere> {
  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhere> anyStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'status'));
    });
  }
}

extension RoomMessageRowQueryWhere on QueryBuilder<RoomMessageRow, RoomMessageRow, QWhereClause> {
  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> idBetween(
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

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> messageIndexEqualTo(
    String messageIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'messageId', value: [messageIndex]),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> messageIndexNotEqualTo(
    String messageIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'messageId',
                lower: [],
                upper: [messageIndex],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'messageId',
                lower: [messageIndex],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'messageId',
                lower: [messageIndex],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'messageId',
                lower: [],
                upper: [messageIndex],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> roomIndexEqualToAnyCreatedAt(
    String roomIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'roomId_createdAt', value: [roomIndex]),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> roomIndexNotEqualToAnyCreatedAt(
    String roomIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [],
                upper: [roomIndex],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [roomIndex],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [roomIndex],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [],
                upper: [roomIndex],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> roomIndexCreatedAtEqualTo(
    String roomIndex,
    DateTime createdAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'roomId_createdAt', value: [roomIndex, createdAt]),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause>
  roomIndexEqualToCreatedAtNotEqualTo(String roomIndex, DateTime createdAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [roomIndex],
                upper: [roomIndex, createdAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [roomIndex, createdAt],
                includeLower: false,
                upper: [roomIndex],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [roomIndex, createdAt],
                includeLower: false,
                upper: [roomIndex],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId_createdAt',
                lower: [roomIndex],
                upper: [roomIndex, createdAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause>
  roomIndexEqualToCreatedAtGreaterThan(
    String roomIndex,
    DateTime createdAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'roomId_createdAt',
          lower: [roomIndex, createdAt],
          includeLower: include,
          upper: [roomIndex],
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> roomIndexEqualToCreatedAtLessThan(
    String roomIndex,
    DateTime createdAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'roomId_createdAt',
          lower: [roomIndex],
          upper: [roomIndex, createdAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> roomIndexEqualToCreatedAtBetween(
    String roomIndex,
    DateTime lowerCreatedAt,
    DateTime upperCreatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'roomId_createdAt',
          lower: [roomIndex, lowerCreatedAt],
          includeLower: includeLower,
          upper: [roomIndex, upperCreatedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> statusEqualTo(
    MessageStatus status,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'status', value: [status]));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> statusNotEqualTo(
    MessageStatus status,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'status',
                lower: [],
                upper: [status],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'status',
                lower: [status],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'status',
                lower: [status],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'status',
                lower: [],
                upper: [status],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> statusGreaterThan(
    MessageStatus status, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'status',
          lower: [status],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> statusLessThan(
    MessageStatus status, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'status',
          lower: [],
          upper: [status],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterWhereClause> statusBetween(
    MessageStatus lowerStatus,
    MessageStatus upperStatus, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'status',
          lower: [lowerStatus],
          includeLower: includeLower,
          upper: [upperStatus],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension RoomMessageRowQueryFilter
    on QueryBuilder<RoomMessageRow, RoomMessageRow, QFilterCondition> {
  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'contentCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  contentCipherElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'contentCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'contentCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'contentCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', length, true, length, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', 0, true, length, include);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  contentCipherLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> contentCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> createdAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> createdAtBetween(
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

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'directPeer'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'directPeer'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'directPeer',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'directPeer',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'directPeer',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'directPeer',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'directPeer',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'directPeer',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'directPeer',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'directPeer',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'directPeer', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyDirectPeerIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'directPeer', value: ''),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> fromMeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'fromMe', value: value));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> idBetween(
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

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'messageId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'messageId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'messageId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'messageId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'messageId', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> messageIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'messageId', value: ''),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'payloadCipher'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'payloadCipher'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'payloadCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  payloadCipherElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'payloadCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'payloadCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'payloadCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'payloadCipher', length, true, length, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'payloadCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'payloadCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'payloadCipher', 0, true, length, include);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  payloadCipherLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'payloadCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> payloadCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'payloadCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'reactionsCipher'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'reactionsCipher'),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reactionsCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  reactionsCipherElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'reactionsCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  reactionsCipherElementLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'reactionsCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reactionsCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', length, true, length, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', 0, true, length, include);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  reactionsCipherLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> reactionsCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'replyTo'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'replyTo'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'replyTo', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'replyTo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'replyTo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'replyTo',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'replyTo',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'replyTo', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'replyTo', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'replyTo',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'replyTo', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyReplyToIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'replyTo', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'roomId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'roomId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'roomId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'roomId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'roomId', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> roomIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'roomId', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  sealedCipherElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherElementBetween(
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

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, true, length, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, length, include);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> sealedCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'senderPubkey'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  legacySenderPubkeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'senderPubkey'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'senderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'senderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'senderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'senderPubkey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'senderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'senderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'senderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'senderPubkey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacySenderPubkeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'senderPubkey', value: ''),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition>
  legacySenderPubkeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'senderPubkey', value: ''),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> statusEqualTo(
    MessageStatus value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'status', value: value));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> statusGreaterThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'status', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> statusLessThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'status', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> statusBetween(
    MessageStatus lower,
    MessageStatus upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'status',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> storedAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'storedAt', value: value));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> storedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'storedAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> storedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'storedAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> storedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'storedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> transportEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'transport', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> transportGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'transport', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> transportLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'transport', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> transportBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'transport',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> typeEqualTo(
    RoomMessageType value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'type', value: value));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> typeGreaterThan(
    RoomMessageType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'type', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> typeLessThan(
    RoomMessageType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'type', value: value),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> typeBetween(
    RoomMessageType lower,
    RoomMessageType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'type',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'wrapToKey'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'wrapToKey'));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'wrapToKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'wrapToKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'wrapToKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'wrapToKey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'wrapToKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'wrapToKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'wrapToKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'wrapToKey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'wrapToKey', value: ''));
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterFilterCondition> legacyWrapToKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'wrapToKey', value: ''),
      );
    });
  }
}

extension RoomMessageRowQueryObject
    on QueryBuilder<RoomMessageRow, RoomMessageRow, QFilterCondition> {}

extension RoomMessageRowQueryLinks
    on QueryBuilder<RoomMessageRow, RoomMessageRow, QFilterCondition> {}

extension RoomMessageRowQuerySortBy on QueryBuilder<RoomMessageRow, RoomMessageRow, QSortBy> {
  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacyDirectPeer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directPeer', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacyDirectPeerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directPeer', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByMessageIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByMessageIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacyReplyTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacyReplyToDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByRoomIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByRoomIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacySenderPubkey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderPubkey', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacySenderPubkeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderPubkey', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByStoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByStoredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByTransport() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByTransportDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacyWrapToKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wrapToKey', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> sortByLegacyWrapToKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wrapToKey', Sort.desc);
    });
  }
}

extension RoomMessageRowQuerySortThenBy
    on QueryBuilder<RoomMessageRow, RoomMessageRow, QSortThenBy> {
  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacyDirectPeer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directPeer', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacyDirectPeerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directPeer', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByMessageIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByMessageIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacyReplyTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacyReplyToDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByRoomIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByRoomIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacySenderPubkey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderPubkey', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacySenderPubkeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'senderPubkey', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByStoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByStoredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByTransport() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByTransportDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'transport', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'type', Sort.desc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacyWrapToKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wrapToKey', Sort.asc);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QAfterSortBy> thenByLegacyWrapToKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wrapToKey', Sort.desc);
    });
  }
}

extension RoomMessageRowQueryWhereDistinct
    on QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> {
  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByContentCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contentCipher');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByLegacyDirectPeer({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'directPeer', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fromMe');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByMessageIndex({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'messageId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByPayloadCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'payloadCipher');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByReactionsCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reactionsCipher');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByLegacyReplyTo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'replyTo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByRoomIndex({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roomId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctBySealedCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sealedCipher');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByLegacySenderPubkey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'senderPubkey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByStoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'storedAt');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByTransport() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'transport');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'type');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageRow, QDistinct> distinctByLegacyWrapToKey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'wrapToKey', caseSensitive: caseSensitive);
    });
  }
}

extension RoomMessageRowQueryProperty
    on QueryBuilder<RoomMessageRow, RoomMessageRow, QQueryProperty> {
  QueryBuilder<RoomMessageRow, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<RoomMessageRow, List<int>, QQueryOperations> contentCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contentCipher');
    });
  }

  QueryBuilder<RoomMessageRow, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<RoomMessageRow, String?, QQueryOperations> legacyDirectPeerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'directPeer');
    });
  }

  QueryBuilder<RoomMessageRow, bool, QQueryOperations> fromMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fromMe');
    });
  }

  QueryBuilder<RoomMessageRow, String, QQueryOperations> messageIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'messageId');
    });
  }

  QueryBuilder<RoomMessageRow, List<int>?, QQueryOperations> payloadCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'payloadCipher');
    });
  }

  QueryBuilder<RoomMessageRow, List<int>?, QQueryOperations> reactionsCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reactionsCipher');
    });
  }

  QueryBuilder<RoomMessageRow, String?, QQueryOperations> legacyReplyToProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'replyTo');
    });
  }

  QueryBuilder<RoomMessageRow, String, QQueryOperations> roomIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roomId');
    });
  }

  QueryBuilder<RoomMessageRow, List<int>?, QQueryOperations> sealedCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sealedCipher');
    });
  }

  QueryBuilder<RoomMessageRow, String?, QQueryOperations> legacySenderPubkeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'senderPubkey');
    });
  }

  QueryBuilder<RoomMessageRow, MessageStatus, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<RoomMessageRow, DateTime, QQueryOperations> storedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'storedAt');
    });
  }

  QueryBuilder<RoomMessageRow, int, QQueryOperations> transportProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'transport');
    });
  }

  QueryBuilder<RoomMessageRow, RoomMessageType, QQueryOperations> typeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'type');
    });
  }

  QueryBuilder<RoomMessageRow, String?, QQueryOperations> legacyWrapToKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'wrapToKey');
    });
  }
}
