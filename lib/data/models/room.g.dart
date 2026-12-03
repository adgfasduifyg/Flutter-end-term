// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetRoomCollection on Isar {
  IsarCollection<Room> get rooms => this.collection();
}

const RoomSchema = CollectionSchema(
  name: r'Room',
  id: -1093513927825131211,
  properties: {
    r'about': PropertySchema(id: 0, name: r'about', type: IsarType.string),
    r'infoAt': PropertySchema(id: 1, name: r'infoAt', type: IsarType.long),
    r'isFavorite': PropertySchema(id: 2, name: r'isFavorite', type: IsarType.bool),
    r'joinRequests': PropertySchema(
      id: 3,
      name: r'joinRequests',
      type: IsarType.objectList,

      target: r'JoinRequestEntry',
    ),
    r'joinState': PropertySchema(
      id: 4,
      name: r'joinState',
      type: IsarType.byte,
      enumMap: _RoomjoinStateEnumValueMap,
    ),
    r'joinedAt': PropertySchema(id: 5, name: r'joinedAt', type: IsarType.dateTime),
    r'keyEpoch': PropertySchema(id: 6, name: r'keyEpoch', type: IsarType.long),
    r'keySetAt': PropertySchema(id: 7, name: r'keySetAt', type: IsarType.long),
    r'kind': PropertySchema(
      id: 8,
      name: r'kind',
      type: IsarType.byte,
      enumMap: _RoomkindEnumValueMap,
    ),
    r'lastFromMe': PropertySchema(id: 9, name: r'lastFromMe', type: IsarType.bool),
    r'lastMessageAt': PropertySchema(id: 10, name: r'lastMessageAt', type: IsarType.dateTime),
    r'lastMessageId': PropertySchema(id: 11, name: r'lastMessageId', type: IsarType.string),
    r'lastPreviewCipher': PropertySchema(
      id: 12,
      name: r'lastPreviewCipher',
      type: IsarType.byteList,
    ),
    r'lastSenderPubkey': PropertySchema(id: 13, name: r'lastSenderPubkey', type: IsarType.string),
    r'lastStatus': PropertySchema(
      id: 14,
      name: r'lastStatus',
      type: IsarType.byte,
      enumMap: _RoomlastStatusEnumValueMap,
    ),
    r'lastSyncAt': PropertySchema(id: 15, name: r'lastSyncAt', type: IsarType.long),
    r'lastType': PropertySchema(
      id: 16,
      name: r'lastType',
      type: IsarType.byte,
      enumMap: _RoomlastTypeEnumValueMap,
    ),
    r'members': PropertySchema(
      id: 17,
      name: r'members',
      type: IsarType.objectList,

      target: r'RoomMemberEntry',
    ),
    r'name': PropertySchema(id: 18, name: r'name', type: IsarType.string),
    r'oldKeysCipher': PropertySchema(id: 19, name: r'oldKeysCipher', type: IsarType.byteList),
    r'ownerPubkey': PropertySchema(id: 20, name: r'ownerPubkey', type: IsarType.string),
    r'roomId': PropertySchema(id: 21, name: r'roomId', type: IsarType.string),
    r'sealedCipher': PropertySchema(id: 22, name: r'sealedCipher', type: IsarType.byteList),
    r'secretCipher': PropertySchema(id: 23, name: r'secretCipher', type: IsarType.byteList),
    r'sentWrapsCipher': PropertySchema(id: 24, name: r'sentWrapsCipher', type: IsarType.byteList),
    r'unreadCount': PropertySchema(id: 25, name: r'unreadCount', type: IsarType.long),
  },

  estimateSize: _roomEstimateSize,
  serialize: _roomSerialize,
  deserialize: _roomDeserialize,
  deserializeProp: _roomDeserializeProp,
  idName: r'id',
  indexes: {
    r'roomId': IndexSchema(
      id: -3609232324653216207,
      name: r'roomId',
      unique: true,
      replace: false,
      properties: [IndexPropertySchema(name: r'roomId', type: IndexType.hash, caseSensitive: true)],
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
  embeddedSchemas: {
    r'RoomMemberEntry': RoomMemberEntrySchema,
    r'JoinRequestEntry': JoinRequestEntrySchema,
  },

  getId: _roomGetId,
  getLinks: _roomGetLinks,
  attach: _roomAttach,
  version: '3.4.1',
);

int _roomEstimateSize(Room object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  {
    final value = object.legacyAbout;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.legacyJoinRequests.length * 3;
  {
    final offsets = allOffsets[JoinRequestEntry]!;
    for (var i = 0; i < object.legacyJoinRequests.length; i++) {
      final value = object.legacyJoinRequests[i];
      bytesCount += JoinRequestEntrySchema.estimateSize(value, offsets, allOffsets);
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
    final value = object.legacyLastSenderPubkey;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.legacyMembers.length * 3;
  {
    final offsets = allOffsets[RoomMemberEntry]!;
    for (var i = 0; i < object.legacyMembers.length; i++) {
      final value = object.legacyMembers[i];
      bytesCount += RoomMemberEntrySchema.estimateSize(value, offsets, allOffsets);
    }
  }
  {
    final value = object.legacyName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.oldKeysCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.legacyOwnerPubkey;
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
    final value = object.secretCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.sentWrapsCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  return bytesCount;
}

void _roomSerialize(
  Room object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.legacyAbout);
  writer.writeLong(offsets[1], object.infoAt);
  writer.writeBool(offsets[2], object.isFavorite);
  writer.writeObjectList<JoinRequestEntry>(
    offsets[3],
    allOffsets,
    JoinRequestEntrySchema.serialize,
    object.legacyJoinRequests,
  );
  writer.writeByte(offsets[4], object.joinState.index);
  writer.writeDateTime(offsets[5], object.joinedAt);
  writer.writeLong(offsets[6], object.keyEpoch);
  writer.writeLong(offsets[7], object.keySetAt);
  writer.writeByte(offsets[8], object.kind.index);
  writer.writeBool(offsets[9], object.lastFromMe);
  writer.writeDateTime(offsets[10], object.lastMessageAt);
  writer.writeString(offsets[11], object.legacyLastMessageId);
  writer.writeByteList(offsets[12], object.lastPreviewCipher);
  writer.writeString(offsets[13], object.legacyLastSenderPubkey);
  writer.writeByte(offsets[14], object.lastStatus.index);
  writer.writeLong(offsets[15], object.lastSyncAt);
  writer.writeByte(offsets[16], object.lastType.index);
  writer.writeObjectList<RoomMemberEntry>(
    offsets[17],
    allOffsets,
    RoomMemberEntrySchema.serialize,
    object.legacyMembers,
  );
  writer.writeString(offsets[18], object.legacyName);
  writer.writeByteList(offsets[19], object.oldKeysCipher);
  writer.writeString(offsets[20], object.legacyOwnerPubkey);
  writer.writeString(offsets[21], object.roomIndex);
  writer.writeByteList(offsets[22], object.sealedCipher);
  writer.writeByteList(offsets[23], object.secretCipher);
  writer.writeByteList(offsets[24], object.sentWrapsCipher);
  writer.writeLong(offsets[25], object.unreadCount);
}

Room _roomDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Room();
  object.legacyAbout = reader.readStringOrNull(offsets[0]);
  object.id = id;
  object.infoAt = reader.readLong(offsets[1]);
  object.isFavorite = reader.readBool(offsets[2]);
  object.legacyJoinRequests =
      reader.readObjectList<JoinRequestEntry>(
        offsets[3],
        JoinRequestEntrySchema.deserialize,
        allOffsets,
        JoinRequestEntry(),
      ) ??
      [];
  object.joinState =
      _RoomjoinStateValueEnumMap[reader.readByteOrNull(offsets[4])] ?? RoomJoinState.member;
  object.joinedAt = reader.readDateTime(offsets[5]);
  object.keyEpoch = reader.readLong(offsets[6]);
  object.keySetAt = reader.readLong(offsets[7]);
  object.kind = _RoomkindValueEnumMap[reader.readByteOrNull(offsets[8])] ?? RoomKind.group;
  object.lastFromMe = reader.readBool(offsets[9]);
  object.lastMessageAt = reader.readDateTimeOrNull(offsets[10]);
  object.legacyLastMessageId = reader.readStringOrNull(offsets[11]);
  object.lastPreviewCipher = reader.readByteList(offsets[12]);
  object.legacyLastSenderPubkey = reader.readStringOrNull(offsets[13]);
  object.lastStatus =
      _RoomlastStatusValueEnumMap[reader.readByteOrNull(offsets[14])] ?? MessageStatus.pending;
  object.lastSyncAt = reader.readLong(offsets[15]);
  object.lastType =
      _RoomlastTypeValueEnumMap[reader.readByteOrNull(offsets[16])] ?? RoomMessageType.text;
  object.legacyMembers =
      reader.readObjectList<RoomMemberEntry>(
        offsets[17],
        RoomMemberEntrySchema.deserialize,
        allOffsets,
        RoomMemberEntry(),
      ) ??
      [];
  object.legacyName = reader.readStringOrNull(offsets[18]);
  object.oldKeysCipher = reader.readByteList(offsets[19]);
  object.legacyOwnerPubkey = reader.readStringOrNull(offsets[20]);
  object.roomIndex = reader.readString(offsets[21]);
  object.sealedCipher = reader.readByteList(offsets[22]);
  object.secretCipher = reader.readByteList(offsets[23]);
  object.sentWrapsCipher = reader.readByteList(offsets[24]);
  object.unreadCount = reader.readLong(offsets[25]);
  return object;
}

P _roomDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readObjectList<JoinRequestEntry>(
                offset,
                JoinRequestEntrySchema.deserialize,
                allOffsets,
                JoinRequestEntry(),
              ) ??
              [])
          as P;
    case 4:
      return (_RoomjoinStateValueEnumMap[reader.readByteOrNull(offset)] ?? RoomJoinState.member)
          as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (_RoomkindValueEnumMap[reader.readByteOrNull(offset)] ?? RoomKind.group) as P;
    case 9:
      return (reader.readBool(offset)) as P;
    case 10:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 11:
      return (reader.readStringOrNull(offset)) as P;
    case 12:
      return (reader.readByteList(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (_RoomlastStatusValueEnumMap[reader.readByteOrNull(offset)] ?? MessageStatus.pending)
          as P;
    case 15:
      return (reader.readLong(offset)) as P;
    case 16:
      return (_RoomlastTypeValueEnumMap[reader.readByteOrNull(offset)] ?? RoomMessageType.text)
          as P;
    case 17:
      return (reader.readObjectList<RoomMemberEntry>(
                offset,
                RoomMemberEntrySchema.deserialize,
                allOffsets,
                RoomMemberEntry(),
              ) ??
              [])
          as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readByteList(offset)) as P;
    case 20:
      return (reader.readStringOrNull(offset)) as P;
    case 21:
      return (reader.readString(offset)) as P;
    case 22:
      return (reader.readByteList(offset)) as P;
    case 23:
      return (reader.readByteList(offset)) as P;
    case 24:
      return (reader.readByteList(offset)) as P;
    case 25:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _RoomjoinStateEnumValueMap = {
  'member': 0,
  'pending': 1,
  'declined': 2,
  'removed': 3,
  'dissolved': 4,
};
const _RoomjoinStateValueEnumMap = {
  0: RoomJoinState.member,
  1: RoomJoinState.pending,
  2: RoomJoinState.declined,
  3: RoomJoinState.removed,
  4: RoomJoinState.dissolved,
};
const _RoomkindEnumValueMap = {'group': 0, 'channel': 1};
const _RoomkindValueEnumMap = {0: RoomKind.group, 1: RoomKind.channel};
const _RoomlastStatusEnumValueMap = {
  'pending': 0,
  'sent': 1,
  'legacyDelivered': 2,
  'failed': 3,
  'received': 4,
  'legacyExpired': 5,
};
const _RoomlastStatusValueEnumMap = {
  0: MessageStatus.pending,
  1: MessageStatus.sent,
  2: MessageStatus.legacyDelivered,
  3: MessageStatus.failed,
  4: MessageStatus.received,
  5: MessageStatus.legacyExpired,
};
const _RoomlastTypeEnumValueMap = {'text': 0, 'system': 1, 'hidden': 2};
const _RoomlastTypeValueEnumMap = {
  0: RoomMessageType.text,
  1: RoomMessageType.system,
  2: RoomMessageType.hidden,
};

Id _roomGetId(Room object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _roomGetLinks(Room object) {
  return [];
}

void _roomAttach(IsarCollection<dynamic> col, Id id, Room object) {
  object.id = id;
}

extension RoomByIndex on IsarCollection<Room> {
  Future<Room?> getByRoomIndex(String roomIndex) {
    return getByIndex(r'roomId', [roomIndex]);
  }

  Room? getByRoomIndexSync(String roomIndex) {
    return getByIndexSync(r'roomId', [roomIndex]);
  }

  Future<bool> deleteByRoomIndex(String roomIndex) {
    return deleteByIndex(r'roomId', [roomIndex]);
  }

  bool deleteByRoomIndexSync(String roomIndex) {
    return deleteByIndexSync(r'roomId', [roomIndex]);
  }

  Future<List<Room?>> getAllByRoomIndex(List<String> roomIndexValues) {
    final values = roomIndexValues.map((e) => [e]).toList();
    return getAllByIndex(r'roomId', values);
  }

  List<Room?> getAllByRoomIndexSync(List<String> roomIndexValues) {
    final values = roomIndexValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'roomId', values);
  }

  Future<int> deleteAllByRoomIndex(List<String> roomIndexValues) {
    final values = roomIndexValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'roomId', values);
  }

  int deleteAllByRoomIndexSync(List<String> roomIndexValues) {
    final values = roomIndexValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'roomId', values);
  }

  Future<Id> putByRoomIndex(Room object) {
    return putByIndex(r'roomId', object);
  }

  Id putByRoomIndexSync(Room object, {bool saveLinks = true}) {
    return putByIndexSync(r'roomId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByRoomIndex(List<Room> objects) {
    return putAllByIndex(r'roomId', objects);
  }

  List<Id> putAllByRoomIndexSync(List<Room> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'roomId', objects, saveLinks: saveLinks);
  }
}

extension RoomQueryWhereSort on QueryBuilder<Room, Room, QWhere> {
  QueryBuilder<Room, Room, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<Room, Room, QAfterWhere> anyLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'lastMessageAt'));
    });
  }
}

extension RoomQueryWhere on QueryBuilder<Room, Room, QWhereClause> {
  QueryBuilder<Room, Room, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<Room, Room, QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> idBetween(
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

  QueryBuilder<Room, Room, QAfterWhereClause> roomIndexEqualTo(String roomIndex) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'roomId', value: [roomIndex]),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> roomIndexNotEqualTo(String roomIndex) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId',
                lower: [],
                upper: [roomIndex],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId',
                lower: [roomIndex],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId',
                lower: [roomIndex],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'roomId',
                lower: [],
                upper: [roomIndex],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastMessageAt', value: [null]),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtIsNotNull() {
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

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtEqualTo(DateTime? lastMessageAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'lastMessageAt', value: [lastMessageAt]),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtNotEqualTo(DateTime? lastMessageAt) {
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

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtGreaterThan(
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

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtLessThan(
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

  QueryBuilder<Room, Room, QAfterWhereClause> lastMessageAtBetween(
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

extension RoomQueryFilter on QueryBuilder<Room, Room, QFilterCondition> {
  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'about'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'about'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'about', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'about',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'about',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'about',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'about', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'about', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'about', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'about',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'about', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyAboutIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'about', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> idBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> infoAtEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'infoAt', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> infoAtGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'infoAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> infoAtLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'infoAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> infoAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'infoAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> isFavoriteEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isFavorite', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'joinRequests', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'joinRequests', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'joinRequests', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'joinRequests', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'joinRequests', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'joinRequests', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinStateEqualTo(RoomJoinState value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'joinState', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinStateGreaterThan(
    RoomJoinState value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'joinState', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinStateLessThan(
    RoomJoinState value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'joinState', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinStateBetween(
    RoomJoinState lower,
    RoomJoinState upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'joinState',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'joinedAt', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'joinedAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'joinedAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> joinedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'joinedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keyEpochEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'keyEpoch', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keyEpochGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'keyEpoch', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keyEpochLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'keyEpoch', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keyEpochBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'keyEpoch',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keySetAtEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'keySetAt', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keySetAtGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'keySetAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keySetAtLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'keySetAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> keySetAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'keySetAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> kindEqualTo(RoomKind value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'kind', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> kindGreaterThan(
    RoomKind value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'kind', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> kindLessThan(
    RoomKind value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'kind', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> kindBetween(
    RoomKind lower,
    RoomKind upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'kind',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastFromMeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastFromMe', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastMessageAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastMessageAt'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastMessageAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'lastMessageAt'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastMessageAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastMessageAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastMessageAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastMessageAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastMessageAtBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastMessageId'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'lastMessageId'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdEqualTo(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdGreaterThan(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdLessThan(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdStartsWith(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdEndsWith(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdContains(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdMatches(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastMessageId', value: ''),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastMessageIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lastMessageId', value: ''),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastPreviewCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastPreviewCipher'),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastPreviewCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastPreviewCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastPreviewCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherElementBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastPreviewCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'lastPreviewCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastSenderPubkey'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastSenderPubkey'),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lastSenderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastSenderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastSenderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastSenderPubkey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lastSenderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lastSenderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lastSenderPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lastSenderPubkey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastSenderPubkey', value: ''),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyLastSenderPubkeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lastSenderPubkey', value: ''),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastStatusEqualTo(MessageStatus value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastStatus', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastStatusGreaterThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastStatus', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastStatusLessThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastStatus', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastStatusBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> lastSyncAtEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastSyncAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastSyncAtGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastSyncAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastSyncAtLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastSyncAt', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastSyncAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastSyncAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastTypeEqualTo(RoomMessageType value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'lastType', value: value));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastTypeGreaterThan(
    RoomMessageType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastType', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastTypeLessThan(
    RoomMessageType value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastType', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> lastTypeBetween(
    RoomMessageType lower,
    RoomMessageType upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastType',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'members', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'members', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'members', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'members', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'members', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'members', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'name'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'name'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameGreaterThan(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameLessThan(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'name', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'name', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'name', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'name', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'oldKeysCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'oldKeysCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'oldKeysCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'oldKeysCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'oldKeysCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'oldKeysCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'oldKeysCipher', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'oldKeysCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'oldKeysCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'oldKeysCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'oldKeysCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> oldKeysCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'oldKeysCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'ownerPubkey'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'ownerPubkey'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ownerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ownerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ownerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ownerPubkey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ownerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ownerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ownerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ownerPubkey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'ownerPubkey', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyOwnerPubkeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ownerPubkey', value: ''),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexGreaterThan(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexLessThan(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'roomId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexMatches(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'roomId', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> roomIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'roomId', value: ''));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherElementBetween(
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

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sealedCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'secretCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'secretCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'secretCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'secretCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'secretCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'secretCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'secretCipher', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'secretCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'secretCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'secretCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'secretCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> secretCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'secretCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sentWrapsCipher'));
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'sentWrapsCipher'),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherElementEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sentWrapsCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sentWrapsCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sentWrapsCipher', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sentWrapsCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sentWrapsCipher', length, true, length, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sentWrapsCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sentWrapsCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sentWrapsCipher', 0, true, length, include);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sentWrapsCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> sentWrapsCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sentWrapsCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> unreadCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'unreadCount', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> unreadCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'unreadCount', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> unreadCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'unreadCount', value: value),
      );
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> unreadCountBetween(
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

extension RoomQueryObject on QueryBuilder<Room, Room, QFilterCondition> {
  QueryBuilder<Room, Room, QAfterFilterCondition> legacyJoinRequestsElement(
    FilterQuery<JoinRequestEntry> q,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'joinRequests');
    });
  }

  QueryBuilder<Room, Room, QAfterFilterCondition> legacyMembersElement(
    FilterQuery<RoomMemberEntry> q,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'members');
    });
  }
}

extension RoomQueryLinks on QueryBuilder<Room, Room, QFilterCondition> {}

extension RoomQuerySortBy on QueryBuilder<Room, Room, QSortBy> {
  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyAbout() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'about', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyAboutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'about', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByInfoAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infoAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByInfoAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infoAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByJoinState() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinState', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByJoinStateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinState', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByJoinedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinedAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByJoinedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinedAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByKeyEpoch() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyEpoch', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByKeyEpochDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyEpoch', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByKeySetAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keySetAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByKeySetAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keySetAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastMessageAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyLastMessageId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyLastMessageIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyLastSenderPubkey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSenderPubkey', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyLastSenderPubkeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSenderPubkey', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastSyncAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastSyncAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastType', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLastTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastType', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyOwnerPubkey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerPubkey', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByLegacyOwnerPubkeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerPubkey', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByRoomIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByRoomIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> sortByUnreadCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.desc);
    });
  }
}

extension RoomQuerySortThenBy on QueryBuilder<Room, Room, QSortThenBy> {
  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyAbout() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'about', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyAboutDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'about', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByInfoAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infoAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByInfoAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'infoAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByIsFavoriteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isFavorite', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByJoinState() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinState', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByJoinStateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinState', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByJoinedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinedAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByJoinedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'joinedAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByKeyEpoch() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyEpoch', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByKeyEpochDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keyEpoch', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByKeySetAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keySetAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByKeySetAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keySetAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByKindDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'kind', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastFromMe', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastMessageAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyLastMessageId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyLastMessageIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastMessageId', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyLastSenderPubkey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSenderPubkey', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyLastSenderPubkeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSenderPubkey', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastStatus', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastSyncAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastSyncAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSyncAt', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastType', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLastTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastType', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyOwnerPubkey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerPubkey', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByLegacyOwnerPubkeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ownerPubkey', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByRoomIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByRoomIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roomId', Sort.desc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.asc);
    });
  }

  QueryBuilder<Room, Room, QAfterSortBy> thenByUnreadCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'unreadCount', Sort.desc);
    });
  }
}

extension RoomQueryWhereDistinct on QueryBuilder<Room, Room, QDistinct> {
  QueryBuilder<Room, Room, QDistinct> distinctByLegacyAbout({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'about', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByInfoAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'infoAt');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByIsFavorite() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isFavorite');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByJoinState() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'joinState');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByJoinedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'joinedAt');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByKeyEpoch() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keyEpoch');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByKeySetAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keySetAt');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByKind() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'kind');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLastFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastFromMe');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLastMessageAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastMessageAt');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLegacyLastMessageId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastMessageId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLastPreviewCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastPreviewCipher');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLegacyLastSenderPubkey({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSenderPubkey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLastStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastStatus');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLastSyncAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSyncAt');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLastType() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastType');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLegacyName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByOldKeysCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'oldKeysCipher');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByLegacyOwnerPubkey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ownerPubkey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByRoomIndex({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roomId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctBySealedCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sealedCipher');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctBySecretCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'secretCipher');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctBySentWrapsCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sentWrapsCipher');
    });
  }

  QueryBuilder<Room, Room, QDistinct> distinctByUnreadCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'unreadCount');
    });
  }
}

extension RoomQueryProperty on QueryBuilder<Room, Room, QQueryProperty> {
  QueryBuilder<Room, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Room, String?, QQueryOperations> legacyAboutProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'about');
    });
  }

  QueryBuilder<Room, int, QQueryOperations> infoAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'infoAt');
    });
  }

  QueryBuilder<Room, bool, QQueryOperations> isFavoriteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isFavorite');
    });
  }

  QueryBuilder<Room, List<JoinRequestEntry>, QQueryOperations> legacyJoinRequestsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'joinRequests');
    });
  }

  QueryBuilder<Room, RoomJoinState, QQueryOperations> joinStateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'joinState');
    });
  }

  QueryBuilder<Room, DateTime, QQueryOperations> joinedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'joinedAt');
    });
  }

  QueryBuilder<Room, int, QQueryOperations> keyEpochProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keyEpoch');
    });
  }

  QueryBuilder<Room, int, QQueryOperations> keySetAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keySetAt');
    });
  }

  QueryBuilder<Room, RoomKind, QQueryOperations> kindProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'kind');
    });
  }

  QueryBuilder<Room, bool, QQueryOperations> lastFromMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastFromMe');
    });
  }

  QueryBuilder<Room, DateTime?, QQueryOperations> lastMessageAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastMessageAt');
    });
  }

  QueryBuilder<Room, String?, QQueryOperations> legacyLastMessageIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastMessageId');
    });
  }

  QueryBuilder<Room, List<int>?, QQueryOperations> lastPreviewCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastPreviewCipher');
    });
  }

  QueryBuilder<Room, String?, QQueryOperations> legacyLastSenderPubkeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSenderPubkey');
    });
  }

  QueryBuilder<Room, MessageStatus, QQueryOperations> lastStatusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastStatus');
    });
  }

  QueryBuilder<Room, int, QQueryOperations> lastSyncAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSyncAt');
    });
  }

  QueryBuilder<Room, RoomMessageType, QQueryOperations> lastTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastType');
    });
  }

  QueryBuilder<Room, List<RoomMemberEntry>, QQueryOperations> legacyMembersProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'members');
    });
  }

  QueryBuilder<Room, String?, QQueryOperations> legacyNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<Room, List<int>?, QQueryOperations> oldKeysCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'oldKeysCipher');
    });
  }

  QueryBuilder<Room, String?, QQueryOperations> legacyOwnerPubkeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ownerPubkey');
    });
  }

  QueryBuilder<Room, String, QQueryOperations> roomIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roomId');
    });
  }

  QueryBuilder<Room, List<int>?, QQueryOperations> sealedCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sealedCipher');
    });
  }

  QueryBuilder<Room, List<int>?, QQueryOperations> secretCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'secretCipher');
    });
  }

  QueryBuilder<Room, List<int>?, QQueryOperations> sentWrapsCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sentWrapsCipher');
    });
  }

  QueryBuilder<Room, int, QQueryOperations> unreadCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'unreadCount');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

const JoinRequestEntrySchema = Schema(
  name: r'JoinRequestEntry',
  id: 6325009547981183734,
  properties: {
    r'at': PropertySchema(id: 0, name: r'at', type: IsarType.long),
    r'nickname': PropertySchema(id: 1, name: r'nickname', type: IsarType.string),
    r'pubkey': PropertySchema(id: 2, name: r'pubkey', type: IsarType.string),
    r'viaKey': PropertySchema(id: 3, name: r'viaKey', type: IsarType.string),
  },

  estimateSize: _joinRequestEntryEstimateSize,
  serialize: _joinRequestEntrySerialize,
  deserialize: _joinRequestEntryDeserialize,
  deserializeProp: _joinRequestEntryDeserializeProp,
);

int _joinRequestEntryEstimateSize(
  JoinRequestEntry object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.nickname;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.pubkey.length * 3;
  {
    final value = object.viaKey;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _joinRequestEntrySerialize(
  JoinRequestEntry object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.at);
  writer.writeString(offsets[1], object.nickname);
  writer.writeString(offsets[2], object.pubkey);
  writer.writeString(offsets[3], object.viaKey);
}

JoinRequestEntry _joinRequestEntryDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = JoinRequestEntry();
  object.at = reader.readLong(offsets[0]);
  object.nickname = reader.readStringOrNull(offsets[1]);
  object.pubkey = reader.readString(offsets[2]);
  object.viaKey = reader.readStringOrNull(offsets[3]);
  return object;
}

P _joinRequestEntryDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension JoinRequestEntryQueryFilter
    on QueryBuilder<JoinRequestEntry, JoinRequestEntry, QFilterCondition> {
  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> atEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'at', value: value));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> atGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'at', value: value),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> atLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'at', value: value),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> atBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'at',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'nickname'));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'nickname'));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nickname', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nickname',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'nickname', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'nickname', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nickname',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'nickname', value: ''));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> nicknameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nickname', value: ''),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyGreaterThan(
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

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyLessThan(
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

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyBetween(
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

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyMatches(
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

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> pubkeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'viaKey'));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'viaKey'));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'viaKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'viaKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'viaKey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'viaKey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'viaKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'viaKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'viaKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'viaKey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'viaKey', value: ''));
    });
  }

  QueryBuilder<JoinRequestEntry, JoinRequestEntry, QAfterFilterCondition> viaKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'viaKey', value: ''));
    });
  }
}

extension JoinRequestEntryQueryObject
    on QueryBuilder<JoinRequestEntry, JoinRequestEntry, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

const RoomMemberEntrySchema = Schema(
  name: r'RoomMemberEntry',
  id: 5379804951116220970,
  properties: {
    r'active': PropertySchema(id: 0, name: r'active', type: IsarType.bool),
    r'changedAt': PropertySchema(id: 1, name: r'changedAt', type: IsarType.long),
    r'nickname': PropertySchema(id: 2, name: r'nickname', type: IsarType.string),
    r'pubkey': PropertySchema(id: 3, name: r'pubkey', type: IsarType.string),
  },

  estimateSize: _roomMemberEntryEstimateSize,
  serialize: _roomMemberEntrySerialize,
  deserialize: _roomMemberEntryDeserialize,
  deserializeProp: _roomMemberEntryDeserializeProp,
);

int _roomMemberEntryEstimateSize(
  RoomMemberEntry object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.nickname;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.pubkey.length * 3;
  return bytesCount;
}

void _roomMemberEntrySerialize(
  RoomMemberEntry object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.active);
  writer.writeLong(offsets[1], object.changedAt);
  writer.writeString(offsets[2], object.nickname);
  writer.writeString(offsets[3], object.pubkey);
}

RoomMemberEntry _roomMemberEntryDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = RoomMemberEntry();
  object.active = reader.readBool(offsets[0]);
  object.changedAt = reader.readLong(offsets[1]);
  object.nickname = reader.readStringOrNull(offsets[2]);
  object.pubkey = reader.readString(offsets[3]);
  return object;
}

P _roomMemberEntryDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension RoomMemberEntryQueryFilter
    on QueryBuilder<RoomMemberEntry, RoomMemberEntry, QFilterCondition> {
  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> activeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'active', value: value));
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> changedAtEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'changedAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> changedAtGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'changedAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> changedAtLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'changedAt', value: value),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> changedAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'changedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'nickname'));
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'nickname'));
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'nickname', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'nickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'nickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'nickname',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'nickname',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'nickname', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'nickname', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'nickname',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'nickname', value: ''));
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> nicknameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'nickname', value: ''),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyGreaterThan(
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

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyLessThan(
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

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyBetween(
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

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'pubkey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyMatches(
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

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'pubkey', value: ''));
    });
  }

  QueryBuilder<RoomMemberEntry, RoomMemberEntry, QAfterFilterCondition> pubkeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'pubkey', value: ''));
    });
  }
}

extension RoomMemberEntryQueryObject
    on QueryBuilder<RoomMemberEntry, RoomMemberEntry, QFilterCondition> {}
