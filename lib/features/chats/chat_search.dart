import '../../domain/chat_models.dart';

/// Local search of the chat list: matches the name and the preview, ignoring
/// case and accents ("viet" finds "Việt", "ca phe" finds "cà phê").
List<ChatSummary> filterChats(List<ChatSummary> chats, String query) {
  final q = foldSearchText(query.trim());
  if (q.isEmpty) return chats;
  return chats
      .where(
        (c) =>
            foldSearchText(c.displayName).contains(q) ||
            foldSearchText(c.lastMessageText ?? '').contains(q),
      )
      .toList();
}

/// Lowercase text without Vietnamese (and French) accents, whether an accent
/// is part of the letter ("ệ") or typed as combining marks after it.
String foldSearchText(String text) {
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    // Combining diacritical marks (U+0300 to U+036F).
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    final ch = String.fromCharCode(rune);
    out.write(_folded[ch] ?? ch);
  }
  return out.toString();
}

const Map<String, String> _groups = <String, String>{
  'a': 'àáạảãâầấậẩẫăằắặẳẵäå',
  'e': 'èéẹẻẽêềếệểễë',
  'i': 'ìíịỉĩîï',
  'o': 'òóọỏõôồốộổỗơờớợởỡö',
  'u': 'ùúụủũưừứựửữûü',
  'y': 'ỳýỵỷỹÿ',
  'd': 'đ',
  'c': 'ç',
  'n': 'ñ',
};

final Map<String, String> _folded = <String, String>{
  for (final entry in _groups.entries)
    for (final rune in entry.value.runes) String.fromCharCode(rune): entry.key,
};
