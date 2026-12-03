import '../../l10n/l10n.dart';

/// Module 4: texts of the dialog shown before leaving a group, unfollowing
/// a channel or deleting an own channel, used by the room page and the chat
/// list so both ask the same thing.
({String title, String message, String confirmLabel}) roomRemovalTexts({
  required bool isGroup,
  required bool isOwner,
  required String name,
}) {
  if (isGroup) {
    return (
      title: l10n.leaveGroup(name),
      message: l10n.membersWillSeeThatYouLeft,
      confirmLabel: l10n.leaveGroup2,
    );
  }
  if (isOwner) {
    return (
      title: l10n.deleteChannel(name),
      message: l10n.theChannelSPostingKeyIs,
      confirmLabel: l10n.deleteChannel2,
    );
  }
  return (
    title: l10n.unfollowChannel(name),
    message: l10n.theChannelSPostsWillBe,
    confirmLabel: l10n.unfollow,
  );
}
