import '../../l10n/l10n.dart';

/// Vietnamese time labels used in the chat list and bubbles.
class TimeFormat {
  TimeFormat._();

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// "09:46" — time inside a bubble.
  static String clock(DateTime t) {
    final l = t.toLocal();
    return '${_two(l.hour)}:${_two(l.minute)}';
  }

  /// Module 2: expiry of a shared file, "09:57, 01/11/2026".
  static String expiry(DateTime t) {
    final l = t.toLocal();
    return '${clock(l)}, ${_two(l.day)}/${_two(l.month)}/${l.year}';
  }

  /// Chat list label: "09:46" today, "Hôm qua" yesterday, weekday this week
  /// ("Th 2" ... "CN"), otherwise "17/10" or "17/10/25" for another year.
  static String listLabel(DateTime t, {DateTime? now}) {
    final n = (now ?? DateTime.now()).toLocal();
    final l = t.toLocal();
    final diff = _daysBetween(l, n);
    if (diff <= 0) return clock(l);
    if (diff == 1) return l10n.yesterday;
    if (diff < 7) return _weekday(l.weekday);
    if (l.year == n.year) return '${_two(l.day)}/${_two(l.month)}';
    return '${_two(l.day)}/${_two(l.month)}/${_two(l.year % 100)}';
  }

  /// Date separator inside a conversation: "Hôm nay", "Hôm qua", "17 tháng 10".
  static String dayHeader(DateTime t, {DateTime? now}) {
    final n = (now ?? DateTime.now()).toLocal();
    final l = t.toLocal();
    final diff = _daysBetween(l, n);
    if (diff <= 0) return l10n.today;
    if (diff == 1) return l10n.yesterday;
    final base = l10n.text(l.day, l.month);
    return l.year == n.year ? base : '$base, ${l.year}';
  }

  /// Calendar days from the local date of [from] to the local date of [to].
  /// Counted on UTC dates: two local midnights can be 23 or 25 hours apart
  /// when daylight saving time starts or ends.
  static int _daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  static String _weekday(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Th 2';
      case DateTime.tuesday:
        return 'Th 3';
      case DateTime.wednesday:
        return 'Th 4';
      case DateTime.thursday:
        return 'Th 5';
      case DateTime.friday:
        return 'Th 6';
      case DateTime.saturday:
        return 'Th 7';
      default:
        return 'CN';
    }
  }
}
