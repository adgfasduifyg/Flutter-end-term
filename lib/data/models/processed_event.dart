import 'package:isar_community/isar.dart';

part 'processed_event.g.dart';

/// Ids of gift-wrap events (kind 1059) already handled, so the same event
/// coming from several relays, or again after a restart, is processed once.
/// Entries older than 14 days can be pruned.
@collection
class ProcessedEvent {
  Id id = Isar.autoIncrement;

  /// 28/11/2026: blind index of the event id (`sealed_rows.dart`), so the
  /// file does not tell which relay events this phone received.
  @Index(unique: true)
  late String eventId;

  /// 1 since the ids are blind indexes (rows from before read another
  /// value and are converted by the migration).
  int format = 1;

  @Index()
  late DateTime processedAt;
}
