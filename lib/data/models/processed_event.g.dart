// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'processed_event.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetProcessedEventCollection on Isar {
  IsarCollection<ProcessedEvent> get processedEvents => this.collection();
}

const ProcessedEventSchema = CollectionSchema(
  name: r'ProcessedEvent',
  id: 7706975299202626835,
  properties: {
    r'eventId': PropertySchema(id: 0, name: r'eventId', type: IsarType.string),
    r'format': PropertySchema(id: 1, name: r'format', type: IsarType.long),
    r'processedAt': PropertySchema(id: 2, name: r'processedAt', type: IsarType.dateTime),
  },

  estimateSize: _processedEventEstimateSize,
  serialize: _processedEventSerialize,
  deserialize: _processedEventDeserialize,
  deserializeProp: _processedEventDeserializeProp,
  idName: r'id',
  indexes: {
    r'eventId': IndexSchema(
      id: -2707901133518603130,
      name: r'eventId',
      unique: true,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'eventId', type: IndexType.hash, caseSensitive: true),
      ],
    ),
    r'processedAt': IndexSchema(
      id: -5706432642518831675,
      name: r'processedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'processedAt', type: IndexType.value, caseSensitive: false),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _processedEventGetId,
  getLinks: _processedEventGetLinks,
  attach: _processedEventAttach,
  version: '3.4.1',
);

int _processedEventEstimateSize(
  ProcessedEvent object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.eventId.length * 3;
  return bytesCount;
}

void _processedEventSerialize(
  ProcessedEvent object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.eventId);
  writer.writeLong(offsets[1], object.format);
  writer.writeDateTime(offsets[2], object.processedAt);
}

ProcessedEvent _processedEventDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ProcessedEvent();
  object.eventId = reader.readString(offsets[0]);
  object.format = reader.readLong(offsets[1]);
  object.id = id;
  object.processedAt = reader.readDateTime(offsets[2]);
  return object;
}

P _processedEventDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _processedEventGetId(ProcessedEvent object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _processedEventGetLinks(ProcessedEvent object) {
  return [];
}

void _processedEventAttach(IsarCollection<dynamic> col, Id id, ProcessedEvent object) {
  object.id = id;
}

extension ProcessedEventByIndex on IsarCollection<ProcessedEvent> {
  Future<ProcessedEvent?> getByEventId(String eventId) {
    return getByIndex(r'eventId', [eventId]);
  }

  ProcessedEvent? getByEventIdSync(String eventId) {
    return getByIndexSync(r'eventId', [eventId]);
  }

  Future<bool> deleteByEventId(String eventId) {
    return deleteByIndex(r'eventId', [eventId]);
  }

  bool deleteByEventIdSync(String eventId) {
    return deleteByIndexSync(r'eventId', [eventId]);
  }

  Future<List<ProcessedEvent?>> getAllByEventId(List<String> eventIdValues) {
    final values = eventIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'eventId', values);
  }

  List<ProcessedEvent?> getAllByEventIdSync(List<String> eventIdValues) {
    final values = eventIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'eventId', values);
  }

  Future<int> deleteAllByEventId(List<String> eventIdValues) {
    final values = eventIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'eventId', values);
  }

  int deleteAllByEventIdSync(List<String> eventIdValues) {
    final values = eventIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'eventId', values);
  }

  Future<Id> putByEventId(ProcessedEvent object) {
    return putByIndex(r'eventId', object);
  }

  Id putByEventIdSync(ProcessedEvent object, {bool saveLinks = true}) {
    return putByIndexSync(r'eventId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByEventId(List<ProcessedEvent> objects) {
    return putAllByIndex(r'eventId', objects);
  }

  List<Id> putAllByEventIdSync(List<ProcessedEvent> objects, {bool saveLinks = true}) {
    return putAllByIndexSync(r'eventId', objects, saveLinks: saveLinks);
  }
}

extension ProcessedEventQueryWhereSort on QueryBuilder<ProcessedEvent, ProcessedEvent, QWhere> {
  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhere> anyProcessedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'processedAt'));
    });
  }
}

extension ProcessedEventQueryWhere on QueryBuilder<ProcessedEvent, ProcessedEvent, QWhereClause> {
  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> idBetween(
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

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> eventIdEqualTo(String eventId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'eventId', value: [eventId]),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> eventIdNotEqualTo(
    String eventId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'eventId',
                lower: [],
                upper: [eventId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'eventId',
                lower: [eventId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'eventId',
                lower: [eventId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'eventId',
                lower: [],
                upper: [eventId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> processedAtEqualTo(
    DateTime processedAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'processedAt', value: [processedAt]),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> processedAtNotEqualTo(
    DateTime processedAt,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'processedAt',
                lower: [],
                upper: [processedAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'processedAt',
                lower: [processedAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'processedAt',
                lower: [processedAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'processedAt',
                lower: [],
                upper: [processedAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> processedAtGreaterThan(
    DateTime processedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'processedAt',
          lower: [processedAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> processedAtLessThan(
    DateTime processedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'processedAt',
          lower: [],
          upper: [processedAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterWhereClause> processedAtBetween(
    DateTime lowerProcessedAt,
    DateTime upperProcessedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'processedAt',
          lower: [lowerProcessedAt],
          includeLower: includeLower,
          upper: [upperProcessedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ProcessedEventQueryFilter
    on QueryBuilder<ProcessedEvent, ProcessedEvent, QFilterCondition> {
  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'eventId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'eventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'eventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'eventId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'eventId',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'eventId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'eventId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'eventId',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'eventId', value: ''));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> eventIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'eventId', value: ''));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> formatEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'format', value: value));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> formatGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'format', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> formatLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'format', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> formatBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'format',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'id', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> idBetween(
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

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> processedAtEqualTo(
    DateTime value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'processedAt', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> processedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'processedAt', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> processedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'processedAt', value: value),
      );
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterFilterCondition> processedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'processedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ProcessedEventQueryObject
    on QueryBuilder<ProcessedEvent, ProcessedEvent, QFilterCondition> {}

extension ProcessedEventQueryLinks
    on QueryBuilder<ProcessedEvent, ProcessedEvent, QFilterCondition> {}

extension ProcessedEventQuerySortBy on QueryBuilder<ProcessedEvent, ProcessedEvent, QSortBy> {
  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> sortByEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> sortByEventIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.desc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> sortByFormat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'format', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> sortByFormatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'format', Sort.desc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> sortByProcessedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'processedAt', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> sortByProcessedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'processedAt', Sort.desc);
    });
  }
}

extension ProcessedEventQuerySortThenBy
    on QueryBuilder<ProcessedEvent, ProcessedEvent, QSortThenBy> {
  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByEventId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByEventIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'eventId', Sort.desc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByFormat() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'format', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByFormatDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'format', Sort.desc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByProcessedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'processedAt', Sort.asc);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QAfterSortBy> thenByProcessedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'processedAt', Sort.desc);
    });
  }
}

extension ProcessedEventQueryWhereDistinct
    on QueryBuilder<ProcessedEvent, ProcessedEvent, QDistinct> {
  QueryBuilder<ProcessedEvent, ProcessedEvent, QDistinct> distinctByEventId({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'eventId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QDistinct> distinctByFormat() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'format');
    });
  }

  QueryBuilder<ProcessedEvent, ProcessedEvent, QDistinct> distinctByProcessedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'processedAt');
    });
  }
}

extension ProcessedEventQueryProperty
    on QueryBuilder<ProcessedEvent, ProcessedEvent, QQueryProperty> {
  QueryBuilder<ProcessedEvent, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ProcessedEvent, String, QQueryOperations> eventIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'eventId');
    });
  }

  QueryBuilder<ProcessedEvent, int, QQueryOperations> formatProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'format');
    });
  }

  QueryBuilder<ProcessedEvent, DateTime, QQueryOperations> processedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'processedAt');
    });
  }
}
