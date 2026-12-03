// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stored_message.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetStoredMessageCollection on Isar {
  IsarCollection<StoredMessage> get storedMessages => this.collection();
}

const StoredMessageSchema = CollectionSchema(
  name: r'StoredMessage',
  id: -8570862029939401256,
  properties: {
    r'contentCipher': PropertySchema(id: 0, name: r'contentCipher', type: IsarType.byteList),
    r'createdAt': PropertySchema(id: 1, name: r'createdAt', type: IsarType.dateTime),
    r'fileCipher': PropertySchema(id: 2, name: r'fileCipher', type: IsarType.byteList),
    r'fileState': PropertySchema(
      id: 3,
      name: r'fileState',
      type: IsarType.byte,
      enumMap: _StoredMessagefileStateEnumValueMap,
    ),
    r'fromMe': PropertySchema(id: 4, name: r'fromMe', type: IsarType.bool),
    r'messageId': PropertySchema(id: 5, name: r'messageId', type: IsarType.string),
    r'notice': PropertySchema(
      id: 6,
      name: r'notice',
      type: IsarType.byte,
      enumMap: _StoredMessagenoticeEnumValueMap,
    ),
    r'peerPubkey': PropertySchema(id: 7, name: r'peerPubkey', type: IsarType.string),
    r'reactionsCipher': PropertySchema(id: 8, name: r'reactionsCipher', type: IsarType.byteList),
    r'replyTo': PropertySchema(id: 9, name: r'replyTo', type: IsarType.string),
    r'rumorCipher': PropertySchema(id: 10, name: r'rumorCipher', type: IsarType.byteList),
    r'sealedCipher': PropertySchema(id: 11, name: r'sealedCipher', type: IsarType.byteList),
    r'sentAt': PropertySchema(id: 12, name: r'sentAt', type: IsarType.dateTime),
    r'status': PropertySchema(
      id: 13,
      name: r'status',
      type: IsarType.byte,
      enumMap: _StoredMessagestatusEnumValueMap,
    ),
    r'storedAt': PropertySchema(id: 14, name: r'storedAt', type: IsarType.dateTime),
  },

  estimateSize: _storedMessageEstimateSize,
  serialize: _storedMessageSerialize,
  deserialize: _storedMessageDeserialize,
  deserializeProp: _storedMessageDeserializeProp,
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
    r'peerPubkey_createdAt': IndexSchema(
      id: 310862039892869805,
      name: r'peerPubkey_createdAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'peerPubkey', type: IndexType.hash, caseSensitive: true),
        IndexPropertySchema(name: r'createdAt', type: IndexType.value, caseSensitive: false),
      ],
    ),
    r'fileState': IndexSchema(
      id: -3585774138324075970,
      name: r'fileState',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'fileState', type: IndexType.value, caseSensitive: false),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _storedMessageGetId,
  getLinks: _storedMessageGetLinks,
  attach: _storedMessageAttach,
  version: '3.4.1',
);

int _storedMessageEstimateSize(
  StoredMessage object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.contentCipher.length;
  {
    final value = object.fileCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  bytesCount += 3 + object.messageIndex.length * 3;
  bytesCount += 3 + object.peerIndex.length * 3;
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
  {
    final value = object.rumorCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  {
    final value = object.sealedCipher;
    if (value != null) {
      bytesCount += 3 + value.length;
    }
  }
  return bytesCount;
}

void _storedMessageSerialize(
  StoredMessage object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeByteList(offsets[0], object.contentCipher);
  writer.writeDateTime(offsets[1], object.createdAt);
  writer.writeByteList(offsets[2], object.fileCipher);
  writer.writeByte(offsets[3], object.fileState.index);
  writer.writeBool(offsets[4], object.fromMe);
  writer.writeString(offsets[5], object.messageIndex);
  writer.writeByte(offsets[6], object.notice.index);
  writer.writeString(offsets[7], object.peerIndex);
  writer.writeByteList(offsets[8], object.reactionsCipher);
  writer.writeString(offsets[9], object.legacyReplyTo);
  writer.writeByteList(offsets[10], object.rumorCipher);
  writer.writeByteList(offsets[11], object.sealedCipher);
  writer.writeDateTime(offsets[12], object.sentAt);
  writer.writeByte(offsets[13], object.status.index);
  writer.writeDateTime(offsets[14], object.storedAt);
}

StoredMessage _storedMessageDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = StoredMessage();
  object.contentCipher = reader.readByteList(offsets[0]) ?? [];
  object.createdAt = reader.readDateTime(offsets[1]);
  object.fileCipher = reader.readByteList(offsets[2]);
  object.fileState =
      _StoredMessagefileStateValueEnumMap[reader.readByteOrNull(offsets[3])] ?? FileState.none;
  object.fromMe = reader.readBool(offsets[4]);
  object.id = id;
  object.messageIndex = reader.readString(offsets[5]);
  object.notice =
      _StoredMessagenoticeValueEnumMap[reader.readByteOrNull(offsets[6])] ?? ChatNotice.none;
  object.peerIndex = reader.readString(offsets[7]);
  object.reactionsCipher = reader.readByteList(offsets[8]);
  object.legacyReplyTo = reader.readStringOrNull(offsets[9]);
  object.rumorCipher = reader.readByteList(offsets[10]);
  object.sealedCipher = reader.readByteList(offsets[11]);
  object.sentAt = reader.readDateTimeOrNull(offsets[12]);
  object.status =
      _StoredMessagestatusValueEnumMap[reader.readByteOrNull(offsets[13])] ?? MessageStatus.pending;
  object.storedAt = reader.readDateTime(offsets[14]);
  return object;
}

P _storedMessageDeserializeProp<P>(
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
      return (reader.readByteList(offset)) as P;
    case 3:
      return (_StoredMessagefileStateValueEnumMap[reader.readByteOrNull(offset)] ?? FileState.none)
          as P;
    case 4:
      return (reader.readBool(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (_StoredMessagenoticeValueEnumMap[reader.readByteOrNull(offset)] ?? ChatNotice.none)
          as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readByteList(offset)) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readByteList(offset)) as P;
    case 11:
      return (reader.readByteList(offset)) as P;
    case 12:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 13:
      return (_StoredMessagestatusValueEnumMap[reader.readByteOrNull(offset)] ??
              MessageStatus.pending)
          as P;
    case 14:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _StoredMessagefileStateEnumValueMap = {
  'none': 0,
  'preparing': 1,
  'uploadFailed': 2,
  'uploaded': 3,
  'waiting': 4,
  'downloaded': 5,
  'downloadFailed': 6,
  'expired': 7,
  'corrupted': 8,
  'unsupported': 9,
  'transferred': 10,
  'notFriends': 11,
};
const _StoredMessagefileStateValueEnumMap = {
  0: FileState.none,
  1: FileState.preparing,
  2: FileState.uploadFailed,
  3: FileState.uploaded,
  4: FileState.waiting,
  5: FileState.downloaded,
  6: FileState.downloadFailed,
  7: FileState.expired,
  8: FileState.corrupted,
  9: FileState.unsupported,
  10: FileState.transferred,
  11: FileState.notFriends,
};
const _StoredMessagenoticeEnumValueMap = {
  'none': 0,
  'keyConfirmed': 1,
  'friendRequest': 2,
  'friendAccepted': 3,
  'friendDeclined': 4,
  'friendRemoved': 5,
  'friendRequestCancelled': 6,
};
const _StoredMessagenoticeValueEnumMap = {
  0: ChatNotice.none,
  1: ChatNotice.keyConfirmed,
  2: ChatNotice.friendRequest,
  3: ChatNotice.friendAccepted,
  4: ChatNotice.friendDeclined,
  5: ChatNotice.friendRemoved,
  6: ChatNotice.friendRequestCancelled,
};
const _StoredMessagestatusEnumValueMap = {
  'pending': 0,
  'sent': 1,
  'legacyDelivered': 2,
  'failed': 3,
  'received': 4,
  'legacyExpired': 5,
};
const _StoredMessagestatusValueEnumMap = {
  0: MessageStatus.pending,
  1: MessageStatus.sent,
  2: MessageStatus.legacyDelivered,
  3: MessageStatus.failed,
  4: MessageStatus.received,
  5: MessageStatus.legacyExpired,
};

Id _storedMessageGetId(StoredMessage object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _storedMessageGetLinks(StoredMessage object) {
  return [];
}

void _storedMessageAttach(IsarCollection<dynamic> col, Id id, StoredMessage object) {
  object.id = id;
}

extension StoredMessageByIndex on IsarCollection<StoredMessage> {
  Future<StoredMessage?> getByMessageIndex(String messageIndex) {
    return getByIndex(r'messageId', [messageIndex]);
  }

  StoredMessage? getByMessageIndexSync(String messageIndex) {
    return getByIndexSync(r'messageId', [messageIndex]);
  }

  Future<bool> deleteByMessageIndex(String messageIndex) {
    return deleteByIndex(r'messageId', [messageIndex]);
  }

  bool deleteByMessageIndexSync(String messageIndex) {
    return deleteByIndexSync(r'messageId', [messageIndex]);
  }

  Future<List<StoredMessage?>> getAllByMessageIndex(List<String> messageIndexValues) {
    final values = messageIndexValues.map((e) => [e]).toList();
    return getAllByIndex(r'messageId', values);
  }

  List<StoredMessage?> getAllByMessageIndexSync(List<String> messageIndexValues) {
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

  Future<Id> putByMessageIndex(StoredMessage object) {
    return putByIndex(r'messageId', object);
  }

  Id putByMessageIndexSync(StoredMessage object, {bool saveLinks = true}) {
    return putByIndexSync(r'messageId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMessageIndex(List<StoredMessage> objects) {
    return putAllByIndex(r'messageId', objects);
  }

  List<Id> putAllByMessageIndexSync(List<StoredMessage> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'messageId', objects, saveLinks: saveLinks);
  }
}

extension StoredMessageQueryWhereSort on QueryBuilder<StoredMessage, StoredMessage, QWhere> {
  QueryBuilder<StoredMessage, StoredMessage, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhere> anyFileState() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'fileState'));
    });
  }
}

extension StoredMessageQueryWhere on QueryBuilder<StoredMessage, StoredMessage, QWhereClause> {
  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> idBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> messageIndexEqualTo(
    String messageIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'messageId', value: [messageIndex]),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> messageIndexNotEqualTo(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> peerIndexEqualToAnyCreatedAt(
    String peerIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'peerPubkey_createdAt', value: [peerIndex]),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> peerIndexNotEqualToAnyCreatedAt(
    String peerIndex,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [],
                upper: [peerIndex],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [peerIndex],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [peerIndex],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [],
                upper: [peerIndex],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> peerIndexCreatedAtEqualTo(
    String peerIndex,
    DateTime createdAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'peerPubkey_createdAt', value: [peerIndex, createdAt]),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> peerIndexEqualToCreatedAtNotEqualTo(
    String peerIndex,
    DateTime createdAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [peerIndex],
                upper: [peerIndex, createdAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [peerIndex, createdAt],
                includeLower: false,
                upper: [peerIndex],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [peerIndex, createdAt],
                includeLower: false,
                upper: [peerIndex],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'peerPubkey_createdAt',
                lower: [peerIndex],
                upper: [peerIndex, createdAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause>
  peerIndexEqualToCreatedAtGreaterThan(
    String peerIndex,
    DateTime createdAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'peerPubkey_createdAt',
          lower: [peerIndex, createdAt],
          includeLower: include,
          upper: [peerIndex],
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> peerIndexEqualToCreatedAtLessThan(
    String peerIndex,
    DateTime createdAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'peerPubkey_createdAt',
          lower: [peerIndex],
          upper: [peerIndex, createdAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> peerIndexEqualToCreatedAtBetween(
    String peerIndex,
    DateTime lowerCreatedAt,
    DateTime upperCreatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'peerPubkey_createdAt',
          lower: [peerIndex, lowerCreatedAt],
          includeLower: includeLower,
          upper: [peerIndex, upperCreatedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> fileStateEqualTo(
    FileState fileState,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'fileState', value: [fileState]),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> fileStateNotEqualTo(
    FileState fileState,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'fileState',
                lower: [],
                upper: [fileState],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'fileState',
                lower: [fileState],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'fileState',
                lower: [fileState],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'fileState',
                lower: [],
                upper: [fileState],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> fileStateGreaterThan(
    FileState fileState, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'fileState',
          lower: [fileState],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> fileStateLessThan(
    FileState fileState, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'fileState',
          lower: [],
          upper: [fileState],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterWhereClause> fileStateBetween(
    FileState lowerFileState,
    FileState upperFileState, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'fileState',
          lower: [lowerFileState],
          includeLower: includeLower,
          upper: [upperFileState],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension StoredMessageQueryFilter on QueryBuilder<StoredMessage, StoredMessage, QFilterCondition> {
  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'contentCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'contentCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'contentCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherElementBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', length, true, length, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', 0, true, length, include);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> contentCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'contentCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> createdAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> createdAtBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'fileCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'fileCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fileCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'fileCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'fileCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fileCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'fileCipher', length, true, length, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'fileCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'fileCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'fileCipher', 0, true, length, include);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'fileCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'fileCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileStateEqualTo(
    FileState value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'fileState', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileStateGreaterThan(
    FileState value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'fileState', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileStateLessThan(
    FileState value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'fileState', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fileStateBetween(
    FileState lower,
    FileState upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'fileState',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> fromMeEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'fromMe', value: value));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> idBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'messageId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexGreaterThan(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexLessThan(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexStartsWith(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexEndsWith(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexContains(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexMatches(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'messageId', value: ''));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> messageIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'messageId', value: ''),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> noticeEqualTo(
    ChatNotice value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'notice', value: value));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> noticeGreaterThan(
    ChatNotice value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'notice', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> noticeLessThan(
    ChatNotice value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'notice', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> noticeBetween(
    ChatNotice lower,
    ChatNotice upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'notice',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'peerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'peerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'peerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'peerPubkey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'peerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'peerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'peerPubkey',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'peerPubkey',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'peerPubkey', value: ''));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> peerIndexIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'peerPubkey', value: ''),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'reactionsCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'reactionsCipher'),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reactionsCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition>
  reactionsCipherElementGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'reactionsCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'reactionsCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherElementBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', length, true, length, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', 0, true, length, include);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition>
  reactionsCipherLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> reactionsCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'reactionsCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'replyTo'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'replyTo'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'replyTo', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToGreaterThan(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToLessThan(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToStartsWith(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'replyTo', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'replyTo', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToMatches(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'replyTo', value: ''));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> legacyReplyToIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'replyTo', value: ''));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'rumorCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'rumorCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rumorCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'rumorCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'rumorCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherElementBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rumorCipher',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rumorCipher', length, true, length, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rumorCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rumorCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rumorCipher', 0, true, length, include);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rumorCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> rumorCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'rumorCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'sealedCipher'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherElementEqualTo(
    int value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherElementGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherElementLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sealedCipher', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherElementBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherLengthEqualTo(
    int length,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, true, length, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, 0, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, false, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', 0, true, length, include);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', length, include, 999999, true);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sealedCipherLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'sealedCipher', lower, includeLower, upper, includeUpper);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sentAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'sentAt'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sentAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'sentAt'));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sentAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'sentAt', value: value));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sentAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'sentAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sentAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'sentAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> sentAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sentAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> statusEqualTo(
    MessageStatus value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'status', value: value));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> statusGreaterThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'status', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> statusLessThan(
    MessageStatus value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'status', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> statusBetween(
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

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> storedAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'storedAt', value: value));
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> storedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'storedAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> storedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'storedAt', value: value),
      );
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterFilterCondition> storedAtBetween(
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
}

extension StoredMessageQueryObject
    on QueryBuilder<StoredMessage, StoredMessage, QFilterCondition> {}

extension StoredMessageQueryLinks on QueryBuilder<StoredMessage, StoredMessage, QFilterCondition> {}

extension StoredMessageQuerySortBy on QueryBuilder<StoredMessage, StoredMessage, QSortBy> {
  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByFileState() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileState', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByFileStateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileState', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByMessageIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByMessageIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByNotice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notice', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByNoticeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notice', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByPeerIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerPubkey', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByPeerIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerPubkey', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByLegacyReplyTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByLegacyReplyToDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortBySentAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentAt', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortBySentAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentAt', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByStoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> sortByStoredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.desc);
    });
  }
}

extension StoredMessageQuerySortThenBy on QueryBuilder<StoredMessage, StoredMessage, QSortThenBy> {
  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByFileState() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileState', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByFileStateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fileState', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByFromMeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'fromMe', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByMessageIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByMessageIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'messageId', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByNotice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notice', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByNoticeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'notice', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByPeerIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerPubkey', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByPeerIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'peerPubkey', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByLegacyReplyTo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByLegacyReplyToDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'replyTo', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenBySentAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentAt', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenBySentAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentAt', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByStoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.asc);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QAfterSortBy> thenByStoredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storedAt', Sort.desc);
    });
  }
}

extension StoredMessageQueryWhereDistinct on QueryBuilder<StoredMessage, StoredMessage, QDistinct> {
  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByContentCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'contentCipher');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByFileCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fileCipher');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByFileState() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fileState');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByFromMe() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'fromMe');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByMessageIndex({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'messageId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByNotice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'notice');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByPeerIndex({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'peerPubkey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByReactionsCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reactionsCipher');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByLegacyReplyTo({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'replyTo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByRumorCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rumorCipher');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctBySealedCipher() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sealedCipher');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctBySentAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sentAt');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status');
    });
  }

  QueryBuilder<StoredMessage, StoredMessage, QDistinct> distinctByStoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'storedAt');
    });
  }
}

extension StoredMessageQueryProperty on QueryBuilder<StoredMessage, StoredMessage, QQueryProperty> {
  QueryBuilder<StoredMessage, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<StoredMessage, List<int>, QQueryOperations> contentCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'contentCipher');
    });
  }

  QueryBuilder<StoredMessage, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<StoredMessage, List<int>?, QQueryOperations> fileCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fileCipher');
    });
  }

  QueryBuilder<StoredMessage, FileState, QQueryOperations> fileStateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fileState');
    });
  }

  QueryBuilder<StoredMessage, bool, QQueryOperations> fromMeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'fromMe');
    });
  }

  QueryBuilder<StoredMessage, String, QQueryOperations> messageIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'messageId');
    });
  }

  QueryBuilder<StoredMessage, ChatNotice, QQueryOperations> noticeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notice');
    });
  }

  QueryBuilder<StoredMessage, String, QQueryOperations> peerIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'peerPubkey');
    });
  }

  QueryBuilder<StoredMessage, List<int>?, QQueryOperations> reactionsCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reactionsCipher');
    });
  }

  QueryBuilder<StoredMessage, String?, QQueryOperations> legacyReplyToProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'replyTo');
    });
  }

  QueryBuilder<StoredMessage, List<int>?, QQueryOperations> rumorCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rumorCipher');
    });
  }

  QueryBuilder<StoredMessage, List<int>?, QQueryOperations> sealedCipherProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sealedCipher');
    });
  }

  QueryBuilder<StoredMessage, DateTime?, QQueryOperations> sentAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sentAt');
    });
  }

  QueryBuilder<StoredMessage, MessageStatus, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<StoredMessage, DateTime, QQueryOperations> storedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'storedAt');
    });
  }
}
