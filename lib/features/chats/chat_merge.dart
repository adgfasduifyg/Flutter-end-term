import '../../domain/chat_models.dart';

/// Module 4: one list of private chats, groups and channels for frame 08.
/// Favorites first, then the newest activity first (the order each list
/// already has); on a tie private chats come first.
List<ChatSummary> mergeChatLists(List<ChatSummary> chats, List<ChatSummary> rooms) {
  if (rooms.isEmpty) return chats;
  if (chats.isEmpty) return rooms;
  final all = <ChatSummary>[...chats, ...rooms];
  final order = <ChatSummary, int>{for (var i = 0; i < all.length; i++) all[i]: i};
  int at(ChatSummary c) => (c.activityAt ?? c.lastMessageAt)?.millisecondsSinceEpoch ?? 0;
  all.sort((a, b) {
    if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
    final byTime = at(b).compareTo(at(a));
    if (byTime != 0) return byTime;
    return order[a]!.compareTo(order[b]!);
  });
  return all;
}
