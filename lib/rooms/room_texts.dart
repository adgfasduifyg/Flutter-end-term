import 'room_engine.dart';
import '../l10n/l10n.dart';

/// Module 4: texts of system lines and previews, built when they
/// are shown so they use the names known at that time.

/// Text of a system line stored as [SystemLine] JSON. [nameOf] gives the
/// name of a member ("Bạn" is used for [me]).
String describeSystemLine(
  String json, {
  required String me,
  required String Function(String) nameOf,
}) {
  final line = SystemLine.parse(json);
  if (line == null) return '';
  String name(String? pubkey, {bool start = true}) {
    if (pubkey == null || pubkey.isEmpty) return start ? l10n.aMember : l10n.aMember2;
    if (pubkey == me) return start ? l10n.you : l10n.you2;
    return nameOf(pubkey);
  }

  String shownMembers() {
    final names = <String>[for (final m in line.members) name(m, start: false)];
    return names.length <= 3
        ? names.join(', ')
        : l10n.andOthers(names.take(3).join(', '), names.length - 3);
  }

  switch (line.event) {
    case 'created':
      return l10n.youCreatedTheGroup;
    case 'joined':
      return l10n.youJoinedTheGroupWithThe;
    case 'invited':
      return l10n.addedYouToTheGroup(name(line.actor));
    case 'join':
      return l10n.joinedTheGroup(name(line.actor));
    case 'leave':
      return l10n.leftTheGroup(name(line.actor));
    case 'add':
      return l10n.added(name(line.actor), shownMembers());
    case 'requested':
      return l10n.lineRequestedMe;
    case 'request':
      return l10n.lineRequest(name(line.actor));
    case 'approved':
      return l10n.lineApprovedMe(name(line.actor));
    case 'declined':
      return l10n.lineDeclinedMe(name(line.actor));
    case 'removedMe':
      return l10n.lineRemovedMe(name(line.actor));
    case 'remove':
      return l10n.lineRemoved(name(line.actor), shownMembers());
    case 'rekey':
      return line.actor == me ? l10n.lineRekeyMe : l10n.lineRekey(name(line.actor));
    case 'dissolved':
      return line.actor == me ? l10n.lineDissolvedMe : l10n.lineDissolved(name(line.actor));
    case 'channelCreated':
      return l10n.youCreatedTheChannelOnlyYou;
    case 'followed':
      return l10n.youAreFollowingThisChannel;
    default:
      return '';
  }
}
