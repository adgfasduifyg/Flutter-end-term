// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get hahaCouldNotStart => 'Haha could not start';

  @override
  String get allDataWasDeletedANew =>
      'All data was deleted. Haha is back to a fresh install.';

  @override
  String get wipeNotCompleteSomeDataMay =>
      'Wipe not complete, some data may remain. Tap the logo 3 times to try again.';

  @override
  String get deleteAllData => 'Delete all data?';

  @override
  String get yourIdentityKeysMessagesAndFiles =>
      'Your identity, keys, messages, files and every setting (language, color theme, icon, app lock) on this phone will be deleted. Haha goes back to a fresh install. This cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get today => 'Today';

  @override
  String text(Object day, Object month) {
    return '$month/$day';
  }

  @override
  String leaveGroup(Object name) {
    return 'Leave group \"$name\"?';
  }

  @override
  String get membersWillSeeThatYouLeft =>
      'Members will see that you left. The group\'s messages on this phone will be deleted. To come back, you need the group\'s new key and the owner\'s approval.';

  @override
  String get leaveGroup2 => 'Leave group';

  @override
  String deleteChannel(Object name) {
    return 'Delete channel \"$name\"?';
  }

  @override
  String get theChannelSPostingKeyIs =>
      'The channel\'s posting key is only on this phone: after deleting, nobody can post to the channel any more. Published posts stay public on the relays.';

  @override
  String get deleteChannel2 => 'Delete channel';

  @override
  String unfollowChannel(Object name) {
    return 'Unfollow channel \"$name\"?';
  }

  @override
  String get theChannelSPostsWillBe =>
      'The channel\'s posts will be deleted from this phone. You can follow again with the channel code.';

  @override
  String get unfollow => 'Unfollow';

  @override
  String get couldNotDecryptThisMessage => '[Could not decrypt this message]';

  @override
  String get invalidPublicKey => 'Invalid public key';

  @override
  String get you => 'You';

  @override
  String get originalIcon => 'Original icon';

  @override
  String get looksLikeANotesApp => 'Looks like a notes app';

  @override
  String get looksLikeAWeatherApp => 'Looks like a weather app';

  @override
  String get looksLikeACalendarApp => 'Looks like a calendar app';

  @override
  String get looksLikeAVoiceRecorderApp => 'Looks like a voice recorder app';

  @override
  String get youConfirmedTheKey => 'You confirmed the key';

  @override
  String get confirmedYourKey => 'Confirmed your key';

  @override
  String get youSentAFriendRequest => 'You sent a friend request';

  @override
  String get wantsToBeYourFriend => 'Wants to be your friend';

  @override
  String get youAcceptedTheFriendRequest => 'You accepted the friend request';

  @override
  String get acceptedTheFriendRequest => 'Accepted the friend request';

  @override
  String get youDeclinedTheFriendRequest => 'You declined the friend request';

  @override
  String get declinedTheFriendRequest => 'Declined the friend request';

  @override
  String get youRemovedThisFriend => 'You removed this friend';

  @override
  String get removedYouAsAFriend => 'Removed you as a friend';

  @override
  String get youWithdrewTheFriendRequest => 'You withdrew the friend request';

  @override
  String get withdrewTheFriendRequest => 'Withdrew the friend request';

  @override
  String youConfirmedSKey(Object peerName) {
    return 'You confirmed $peerName\'s key';
  }

  @override
  String confirmedYourKey2(Object peerName) {
    return '$peerName confirmed your key';
  }

  @override
  String youSentAFriendRequestTo(Object peerName) {
    return 'You sent a friend request to $peerName';
  }

  @override
  String wantsToBeYourFriend2(Object peerName) {
    return '$peerName wants to be your friend';
  }

  @override
  String youAndAreNowFriendsAnd(Object peerName) {
    return 'You and $peerName are now friends and can send each other files';
  }

  @override
  String acceptedYourFriendRequestYouCan(Object peerName) {
    return '$peerName accepted your friend request, you can now send each other files';
  }

  @override
  String youDeclinedSFriendRequest(Object peerName) {
    return 'You declined $peerName\'s friend request';
  }

  @override
  String declinedTheFriendRequest2(Object peerName) {
    return '$peerName declined the friend request';
  }

  @override
  String youRemovedAsAFriend(Object peerName) {
    return 'You removed $peerName as a friend';
  }

  @override
  String removedYouAsAFriend2(Object peerName) {
    return '$peerName removed you as a friend';
  }

  @override
  String withdrewTheFriendRequest2(Object peerName) {
    return '$peerName withdrew the friend request';
  }

  @override
  String get fileTooLarge => 'The file is too large for the free space.';

  @override
  String get invalidFileInformation => 'Invalid file information';

  @override
  String get couldNotConnectToThisRelay =>
      'Could not connect to this relay (wrong address, relay offline or blocked by the network). Haha only adds relays it could connect to.';

  @override
  String get thisPhoneCannotChangeTheIcon =>
      'This phone cannot change the icon.';

  @override
  String get publicKeyCopied => 'Public key copied';

  @override
  String get account => 'Account';

  @override
  String get anonymousNoSignUp => 'Anonymous · no sign-up';

  @override
  String get nickname => 'NICKNAME';

  @override
  String get changeNickname => 'Change nickname';

  @override
  String get yourNicknameIsShownToOthers =>
      'Your nickname is shown to others. You can change it at any time.';

  @override
  String get publicKey => 'PUBLIC KEY';

  @override
  String publicKey2(Object npub) {
    return 'Public key $npub';
  }

  @override
  String get copyPublicKey => 'Copy public key';

  @override
  String get thisKeyIsYourIdentityNo =>
      'This key is your identity, no account needed. Send it to friends so they can message you.';

  @override
  String get myQrCode => 'My QR code';

  @override
  String get scanQrCode => 'Scan QR code';

  @override
  String get back => 'Back';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String leaveEmptyToUseTheDefault(Object defaultName) {
    return 'Leave empty to use the default name $defaultName.';
  }

  @override
  String get save => 'Save';

  @override
  String get couldNotLoadTheChatList => 'Could not load the chat list.';

  @override
  String get noChatsFound => 'No chats found.';

  @override
  String get chats => 'Chats';

  @override
  String get connecting => 'Connecting…';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get newText => 'New';

  @override
  String get noChatsYet => 'No chats yet';

  @override
  String get pasteThePublicKeyNpubOf =>
      'Paste the public key (npub) of the person you want to message to start a private conversation.';

  @override
  String get startANewChat => 'Start a new chat';

  @override
  String get close => 'Close';

  @override
  String get newMessage => 'New message';

  @override
  String get pasteTheOtherPersonSPublic =>
      'Paste the other person\'s public key (npub)';

  @override
  String get newGroup => 'New group';

  @override
  String get nameTheGroupAndAddMembers => 'Name the group and add members';

  @override
  String get joinWithAGroupKey => 'Join with a group key';

  @override
  String get enterTheKeyOrScanThe =>
      'Enter the key or scan the group key QR code';

  @override
  String get newChannel => 'New channel';

  @override
  String get createYourOwnChannel => 'Create your own channel';

  @override
  String get followAChannel => 'Follow a channel';

  @override
  String get scanAChannelQrCodeTo =>
      'Scan a channel QR code to always get new posts';

  @override
  String get pasteThePublicKeyOfThe =>
      'Paste the public key of the person you want to message.';

  @override
  String get invalidPublicKeyCheckTheNpub =>
      'Invalid public key. Check the npub you were sent.';

  @override
  String get thisIsYourOwnPublicKey => 'This is your own public key.';

  @override
  String get theClipboardIsEmpty => 'The clipboard is empty.';

  @override
  String get couldNotCreateTheChatPlease =>
      'Could not create the chat. Please try again.';

  @override
  String get startChatting => 'Start chatting';

  @override
  String get publicKey3 => 'Public key';

  @override
  String get pasteThePublicKeyNpubThe =>
      'Paste the public key (npub) the other person sent you. nprofile, nostr: links and hex keys work too.';

  @override
  String get pasteFromClipboard => 'Paste from clipboard';

  @override
  String get nicknameOptional => 'Nickname (optional)';

  @override
  String get onlySavedOnThisPhoneThe =>
      'Only saved on this phone, the other person cannot see it.';

  @override
  String get paste => 'Paste';

  @override
  String get exampleMinh => 'Example: Minh';

  @override
  String block(Object displayName) {
    return 'Block $displayName?';
  }

  @override
  String unblock(Object displayName) {
    return 'Unblock $displayName?';
  }

  @override
  String get hahaWillIgnoreEveryMessageFile =>
      'Haha will ignore every message, file and invite from this person, even if you delete the chat. They are not told.';

  @override
  String get youWillGetMessagesFilesAnd =>
      'You will get messages, files and invites from this person again.';

  @override
  String get block2 => 'Block';

  @override
  String get unblock2 => 'Unblock';

  @override
  String get deleteChat => 'Delete chat?';

  @override
  String allMessagesWithWillBeDeleted(Object displayName) {
    return 'All messages with $displayName will be deleted from this phone. This cannot be undone.';
  }

  @override
  String get thatDidNotWorkPleaseTry => 'That did not work. Please try again.';

  @override
  String get deleteChannelFromPhone => 'Delete channel from phone';

  @override
  String get unfollowChannel2 => 'Unfollow channel';

  @override
  String get deleteChat2 => 'Delete chat';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get blocked => 'Blocked';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String unreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
    );
    return '$_temp0';
  }

  @override
  String comingSoon2(Object title) {
    return '$title, coming soon';
  }

  @override
  String get sending => 'Sending';

  @override
  String get sent => 'Sent';

  @override
  String get sendingFailed => 'Sending failed';

  @override
  String get favorite => 'Favorite';

  @override
  String block3(Object name) {
    return 'Block $name?';
  }

  @override
  String unblock3(Object name) {
    return 'Unblock $name?';
  }

  @override
  String get youWillNoLongerGetMessages =>
      'You will no longer get messages from this person. They are not told.';

  @override
  String get youWillGetMessagesFromThis =>
      'You will get messages from this person again.';

  @override
  String removeAsAFriend(Object name) {
    return 'Remove $name as a friend?';
  }

  @override
  String youWillNoLongerBeAble(Object name) {
    return 'You will no longer be able to send each other files (messages still work). $name will be told.';
  }

  @override
  String get removeFriend => 'Remove friend';

  @override
  String allMessagesWithWillBeDeleted2(Object displayName, Object b) {
    return 'All messages with $displayName will be deleted from this phone. ${b}This cannot be undone.';
  }

  @override
  String get couldNotDeleteTheChatPlease =>
      'Could not delete the chat. Please try again.';

  @override
  String get addFriend => 'Add friend';

  @override
  String onlyFriendsCanSendEachOther(Object name) {
    return 'Only friends can send each other files. $name has to accept.';
  }

  @override
  String get friendRequestSent => 'Friend request sent';

  @override
  String waitingForToAccept(Object name) {
    return 'Waiting for $name to accept';
  }

  @override
  String get withdrawRequest => 'Withdraw request';

  @override
  String get acceptFriendRequest => 'Accept friend request';

  @override
  String wantsToBeFriendsToSend(Object name) {
    return '$name wants to be friends to send each other files';
  }

  @override
  String get decline => 'Decline';

  @override
  String get friends => 'Friends';

  @override
  String get youCanSendFilesStraightTo =>
      'You can send files straight to each other';

  @override
  String get contactNotFound => 'Contact not found.';

  @override
  String get safetyNumber => 'SAFETY NUMBER';

  @override
  String get verified => 'Verified';

  @override
  String turnOnWhenThisNumberMatches(Object name) {
    return 'Turn on when this number matches the one on $name\'s phone. They will be told.';
  }

  @override
  String get friends2 => 'FRIENDS';

  @override
  String get rename => 'Rename';

  @override
  String unblock4(Object name) {
    return 'Unblock $name';
  }

  @override
  String block4(Object name) {
    return 'Block $name';
  }

  @override
  String get copied => 'Copied';

  @override
  String get notVerified => 'Not verified';

  @override
  String get thisNameIsOnlySavedOn => 'This name is only saved on your phone.';

  @override
  String get couldNotSendTheMessagePlease =>
      'Could not send the message. Please try again.';

  @override
  String get couldNotResendPleaseTryAgain =>
      'Could not resend. Please try again.';

  @override
  String get messageCopied => 'Message copied';

  @override
  String get couldNotSendTheFilePlease =>
      'Could not send the file. Please try again.';

  @override
  String get couldNotSendTryAgainLater => 'Could not send. Try again later.';

  @override
  String savedTo(Object location) {
    return 'Saved to $location';
  }

  @override
  String get couldNotSaveTheFileTry =>
      'Could not save the file. Try again later.';

  @override
  String get couldNotReceiveItAgainTry =>
      'Could not receive it again. Try again later.';

  @override
  String get sendDirectlyWhileTorIsOn => 'Send directly while Tor is on?';

  @override
  String get receiveDirectlyWhileTorIsOn => 'Receive directly while Tor is on?';

  @override
  String get messagesStillGoThroughTorBut =>
      'Messages still go through Tor, but files go straight between the two phones, so the other phone will see your IP address. The file content is still end-to-end encrypted.';

  @override
  String get sendDirectlyAnyway => 'Send directly anyway';

  @override
  String get receiveDirectlyAnyway => 'Receive directly anyway';

  @override
  String get couldNotConnectDirectlyTryAgain =>
      'Could not connect directly. Try again later.';

  @override
  String get couldNotCancelPleaseTryAgain =>
      'Could not cancel. Please try again.';

  @override
  String get resend => 'Resend';

  @override
  String get copy => 'Copy';

  @override
  String get cancelSending => 'Cancel sending';

  @override
  String get couldNotUnblockPleaseTryAgain =>
      'Could not unblock. Please try again.';

  @override
  String get privateMessagesAreEndToEnd =>
      'Private messages are end-to-end encrypted';

  @override
  String sProfile(Object name) {
    return '$name\'s profile';
  }

  @override
  String get contactInfo => 'Contact info';

  @override
  String privateGroupMembers(int membersLength) {
    String _temp0 = intl.Intl.pluralLogic(
      membersLength,
      locale: localeName,
      other: '$membersLength members',
      one: '1 member',
    );
    return 'Private group · $_temp0';
  }

  @override
  String get publicChannelYouAreTheOwner =>
      'Public channel · you are the owner';

  @override
  String get publicChannel => 'Public channel';

  @override
  String get groupKey => 'Group key';

  @override
  String get channelQrCode => 'Channel QR code';

  @override
  String get qrCodeAndKeyToInvite => 'QR code and key to invite others';

  @override
  String get soOthersCanFollowTheChannel => 'So others can follow the channel';

  @override
  String get addMembers => 'Add members';

  @override
  String members(Object membersLength) {
    return 'Members · $membersLength';
  }

  @override
  String get groupCreator => 'Group creator';

  @override
  String get couldNotSendPleaseTryAgain => 'Could not send. Please try again.';

  @override
  String get couldNotLeaveTheGroupPlease =>
      'Could not leave the group. Please try again.';

  @override
  String get message => 'Message...';

  @override
  String get postToTheChannel => 'Post to the channel...';

  @override
  String get notSentTapToResend => 'Not sent · Tap to resend';

  @override
  String groupMembers(int membersLength) {
    String _temp0 = intl.Intl.pluralLogic(
      membersLength,
      locale: localeName,
      other: '$membersLength members',
      one: '1 member',
    );
    return 'Group · $_temp0';
  }

  @override
  String get publicChannelOnlyYouPost => 'Public channel · only you post';

  @override
  String get groupInfo => 'Group info';

  @override
  String get channelInfo => 'Channel info';

  @override
  String members2(int membersLength) {
    String _temp0 = intl.Intl.pluralLogic(
      membersLength,
      locale: localeName,
      other: '$membersLength members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get thisGroupOrChannelIsNo =>
      'This group or channel is no longer on this phone.';

  @override
  String get sendFile => 'Send file';

  @override
  String get send => 'Send';

  @override
  String get youBlockedThisPerson => 'You blocked this person';

  @override
  String file(Object fileName, Object size, Object status) {
    return 'File $fileName, $size$status';
  }

  @override
  String get saveFileToPhone => 'Save file to phone';

  @override
  String get receiveAgain => 'Receive again';

  @override
  String pictureTapToViewFullScreen(Object fileName) {
    return 'Picture $fileName. Tap to view full screen';
  }

  @override
  String get cannotShowThisPicture => 'Cannot show this picture.';

  @override
  String encrypting(Object f) {
    return 'Encrypting $f';
  }

  @override
  String get encrypting2 => 'Encrypting';

  @override
  String get connectingDirectly => 'Connecting directly';

  @override
  String sendingDirectly(Object f) {
    return 'Sending directly $f';
  }

  @override
  String receiving(Object f) {
    return 'Receiving $f';
  }

  @override
  String get checking => 'Checking';

  @override
  String saving(Object f) {
    return 'Saving $f';
  }

  @override
  String get torIsOnSendingDirectlyLets =>
      'Tor is on: sending directly lets the receiver\'s phone see your IP address';

  @override
  String get torIsOnReceivingDirectlyLets =>
      'Tor is on: receiving directly lets the sender\'s phone see your IP address';

  @override
  String get noDirectConnectionYetHahaWill =>
      'No direct connection yet, Haha will try again';

  @override
  String get interruptedHahaWillContinueSending =>
      'Interrupted, Haha will continue sending';

  @override
  String get waitingToSend => 'Waiting to send';

  @override
  String get notSentYet => 'Not sent yet';

  @override
  String get waitingForTheReceiverToOpen =>
      'Waiting for the receiver to open Haha';

  @override
  String get deliveredToTheReceiverSPhone =>
      'Delivered to the receiver\'s phone';

  @override
  String get waitingForTheSenderSPhone =>
      'Waiting for the sender\'s phone to open Haha';

  @override
  String get receivingFailed => 'Receiving failed';

  @override
  String get filesAreOnlyReceivedFromFriends =>
      'Files are only received from friends';

  @override
  String get theFileHasExpired => 'The file has expired';

  @override
  String get theFileIsDamagedOrWas => 'The file is damaged or was changed';

  @override
  String get hahaCannotOpenThisFile => 'Haha cannot open this file';

  @override
  String expiresAt(Object when) {
    return 'Expires at $when';
  }

  @override
  String expiredAt(Object when) {
    return 'Expired at $when';
  }

  @override
  String get theFileIsRenamedToThe =>
      'The file is renamed to the time it was picked. It is encrypted on the phone, then goes straight to the receiver\'s phone while you both have Haha open (also in the background), through no server. The phone keeps a file waiting to be sent for up to 72 hours.';

  @override
  String get fileTooLarge2 => 'File too large';

  @override
  String get thisFileIsTooLargeTo =>
      'The file is too large for the free space.';

  @override
  String wantsToBeFriendsToSend2(Object peerName) {
    return '$peerName wants to be friends to send each other files';
  }

  @override
  String get accept => 'Accept';

  @override
  String onlyFriendsCanSendEachOther2(Object peerName, Object peerName2) {
    return 'Only friends can send each other files. Send a friend request to $peerName? When $peerName2 accepts, you can send files straight to each other.';
  }

  @override
  String get sendFriendRequest => 'Send friend request';

  @override
  String sentYouAFriendRequestAccept(Object peerName) {
    return '$peerName sent you a friend request. Accept so you can send files straight to each other.';
  }

  @override
  String youSentAFriendRequestWhen(Object peerName) {
    return 'You sent a friend request. When $peerName accepts, you can send each other files.';
  }

  @override
  String get filesGoToFriendsOnly => 'Files go to friends only';

  @override
  String get tapToResend => 'Tap to resend';

  @override
  String get openSettingsAppsHaha => 'Open Settings > Apps > Haha.';

  @override
  String get chooseBatteryOrBatterySaver =>
      'Choose Battery (or Battery saver).';

  @override
  String get chooseUnrestricted => 'Choose Unrestricted.';

  @override
  String get turnOnAutoStartIfYour =>
      'Turn on Auto-start if your phone has it.';

  @override
  String get guide => 'Guide';

  @override
  String get turnOffBatteryOptimization => 'Turn off battery optimization';

  @override
  String get somePhonesXiaomiOppoSamsungStill =>
      'Some phones (Xiaomi, OPPO, Samsung…) still close Haha in the background. Follow these steps:';

  @override
  String get openBatterySettings => 'Open battery settings';

  @override
  String get done => 'Done';

  @override
  String get permissionCheck => 'Permission check';

  @override
  String get hahaSPermissions => 'Haha\'s permissions';

  @override
  String get turnHahaSPermissionsBackOn => 'Turn Haha\'s permissions back on';

  @override
  String get everyPermissionHahaNeedsIsOn =>
      'Every permission Haha needs is on. Messages arrive even when the app is closed.';

  @override
  String get hahaChecksItsPermissionsAtEvery =>
      'Haha checks its permissions at every launch. A permission was turned off, so messages may arrive late.';

  @override
  String get internetConnection => 'Internet connection';

  @override
  String get notifications => 'Notifications';

  @override
  String get background => 'Background';

  @override
  String get turnPermissionsBackOn => 'Turn permissions back on';

  @override
  String get later => 'Later';

  @override
  String get couldNotFinishPleaseTryAgain =>
      'Could not finish. Please try again.';

  @override
  String get step13 => 'Step 1/3';

  @override
  String get wiFiAndMobileData => 'Wi‑Fi and mobile data';

  @override
  String get hahaSendsAndReceivesMessagesThrough =>
      'Haha sends and receives messages through Nostr relays on the Internet, so it needs Wi‑Fi or mobile data.';

  @override
  String get connectingToTheTorNetworkThe =>
      'Connecting to the Tor network… The first time can take a few minutes.';

  @override
  String get couldNotConnectToTheTor =>
      'Could not connect to the Tor network. Your network may block Tor: try again, or turn Tor off to connect directly.';

  @override
  String get noInternetConnectionYetTurnOn =>
      'No Internet connection yet. Turn on Wi‑Fi or mobile data and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get allowConnection => 'Allow connection';

  @override
  String get step23 => 'Step 2/3';

  @override
  String get getMessageNotifications => 'Get message notifications';

  @override
  String get letHahaTellYouAboutNew =>
      'Let Haha tell you about new messages, even when the app is not open.';

  @override
  String get notificationsAreOn => 'Notifications are on.';

  @override
  String get notificationsAreNotOnYouCan =>
      'Notifications are not on. You can try again, or turn them on later in Settings.';

  @override
  String get continueText => 'Continue';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get step33 => 'Step 3/3';

  @override
  String get allowRunningInTheBackground => 'Allow running in the background';

  @override
  String get keepsTheRelayConnectionWhenYou =>
      'Keeps the relay connection when you leave the app, so messages arrive on time.';

  @override
  String get seeHowToTurnOffBattery =>
      'See how to turn off battery optimization';

  @override
  String get hahaMayRunInTheBackground => 'Haha may run in the background.';

  @override
  String get hahaMayNotRunInThe =>
      'Haha may not run in the background, so messages may arrive late when you leave the app.';

  @override
  String get finish => 'Finish';

  @override
  String get privateAnonymousMessagingNoSignUp =>
      'Private, anonymous messaging.\nNo sign-up, no phone number.';

  @override
  String get fast => 'Fast';

  @override
  String get messagesArriveInstantlyThroughTheWorldwide =>
      'Messages arrive instantly through the worldwide\nNostr relay network, with no central server.';

  @override
  String get n1Second => '< 1 second';

  @override
  String get free => 'Free';

  @override
  String get noAdsNoFeesHahaIs =>
      'No ads, no fees.\nHaha is free for everyone.';

  @override
  String get n0 => '\$0';

  @override
  String get secure => 'Secure';

  @override
  String get noPhoneNumberNoEmailOnly =>
      'No phone number, no email. Only you\nand the receiver can read the messages.';

  @override
  String get switchToLightTheme => 'Switch to light theme';

  @override
  String get switchToDarkTheme => 'Switch to dark theme';

  @override
  String get startMessaging => 'Start messaging';

  @override
  String get connectThroughTheTorNetwork => 'Connect through the Tor network';

  @override
  String get onlyMessagesGoThroughTorHides =>
      'Only messages go through Tor (hides your IP, slower). Haha asks before sending a file directly.';

  @override
  String messageMeOnHahaOpenHaha(Object npub) {
    return 'Message me on Haha: open Haha, choose Scan QR code and scan this code.\nMy public key: $npub';
  }

  @override
  String get couldNotOpenTheShareSheet =>
      'Could not open the share sheet. Please try again.';

  @override
  String pictureSavedTo(Object location) {
    return 'Picture saved to $location';
  }

  @override
  String get notEnoughFreeSpaceToSave =>
      'Not enough free space to save the picture.';

  @override
  String get couldNotSaveThePicturePlease =>
      'Could not save the picture. Please try again.';

  @override
  String get scanThisCodeToMessageYou => 'Scan this code to message you';

  @override
  String get yourQrCode => 'Your QR code';

  @override
  String get share => 'Share';

  @override
  String get savePicture => 'Save picture';

  @override
  String get thisIsYourOwnQrCode => 'This is your own QR code.';

  @override
  String get thisIsNotAHahaQr => 'This is not a Haha QR code.';

  @override
  String get myCode => 'My code';

  @override
  String get scanCode => 'Scan code';

  @override
  String get cannotReadThisPictureChooseAnother =>
      'Cannot read this picture. Choose another one.';

  @override
  String get noQrCodeFoundInThis => 'No QR code found in this picture.';

  @override
  String get theQrCodeOnlyHoldsYour =>
      'The QR code only holds your public key, no messages or personal data.';

  @override
  String get cannotOpenTheCameraYouCan =>
      'Cannot open the camera. You can still pick a QR code picture from the gallery.';

  @override
  String get hahaNeedsTheCameraToScan =>
      'Haha needs the camera to scan QR codes. Camera pictures are only read on this phone.';

  @override
  String get allowCamera => 'Allow camera';

  @override
  String get theCameraPermissionIsOffTurn =>
      'The camera permission is off. Turn on Camera for Haha in Settings.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get putTheOtherPersonSQr =>
      'Put the other person\'s QR code inside the frame';

  @override
  String get pickAQrCodePictureFrom =>
      'Pick a QR code picture from the gallery';

  @override
  String get openChat => 'Open chat';

  @override
  String get connect => 'Connect';

  @override
  String get confirmKey => 'Confirm key';

  @override
  String youAreBlockingUnblockThemIn(Object name) {
    return 'You are blocking $name. Unblock them in their profile to send messages.';
  }

  @override
  String youConfirmedSKeyBefore(Object name) {
    return 'You confirmed $name\'s key before.';
  }

  @override
  String get hahaWillOpenAChatWith =>
      'Haha will open a chat with this person and tell them you confirmed their key.';

  @override
  String sKeyWillBeMarkedAs(Object name, Object name2) {
    return '$name\'s key will be marked as verified, and $name2 will be told that you confirmed their key.';
  }

  @override
  String get couldNotConnectPleaseTryAgain =>
      'Could not connect. Please try again.';

  @override
  String get thisPersonIsAlreadyInThe => 'This person is already in the group.';

  @override
  String groupKeySentToPeople(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added people',
      one: '1 person',
    );
    return 'Group key sent to $_temp0';
  }

  @override
  String get couldNotAddPleaseTryAgain => 'Could not add. Please try again.';

  @override
  String newGroup2(Object groupName) {
    return '$groupName · new group';
  }

  @override
  String members3(Object m, int membersLength) {
    String _temp0 = intl.Intl.pluralLogic(
      membersLength,
      locale: localeName,
      other: '$membersLength members',
      one: '1 member',
    );
    return '$m · $_temp0';
  }

  @override
  String selectPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return 'Select $_temp0';
  }

  @override
  String addPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return 'Add $_temp0';
  }

  @override
  String get pasteAPublicKeyNpub1 => 'Paste a public key (npub1...)';

  @override
  String get add => 'Add';

  @override
  String get contacts => 'Contacts';

  @override
  String get noPrivateChatsYetPasteThe =>
      'No private chats yet. Paste the public key of the person you want to add, or send them the group key after creating the group.';

  @override
  String get alreadyInTheGroup => 'Already in the group';

  @override
  String get selected => 'Selected';

  @override
  String get notSelected => 'Not selected';

  @override
  String get couldNotJoinTheGroupPlease =>
      'Could not join the group. Please try again.';

  @override
  String get couldNotFollowTheChannelPlease =>
      'Could not follow the channel. Please try again.';

  @override
  String get openGroup => 'Open group';

  @override
  String get openChannel => 'Open channel';

  @override
  String get follow => 'Follow';

  @override
  String get joinGroup => 'Join group';

  @override
  String get channelCode => 'Channel code';

  @override
  String get invalidGroupKeyCheckTheKey =>
      'Invalid group key. Check the key you were sent.';

  @override
  String get invalidChannelCodeCheckTheCode =>
      'Invalid channel code. Check the code you were sent.';

  @override
  String get enterTheGroupKeyYouWere =>
      'Enter the group key you were sent, or scan the group key QR code.';

  @override
  String get pasteTheChannelCodeYouWere =>
      'Paste the channel code you were sent, or scan the channel QR code.';

  @override
  String get preview => 'Preview';

  @override
  String get lookingForTheGroupOnThe =>
      'Looking for the group on the Nostr network…';

  @override
  String get lookingForTheChannelOnThe =>
      'Looking for the channel on the Nostr network…';

  @override
  String get cannotCheckRightNowCheckYour =>
      'Cannot check right now. Check your connection and try again.';

  @override
  String get group => 'Group';

  @override
  String groupMembers2(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return 'Group · $_temp0';
  }

  @override
  String get theKeyIsValidButNo =>
      'The key is valid but no group info was found on the relays yet. You can still ask to join: you can read messages once the owner approves, and the group name will update when new messages arrive.';

  @override
  String get theCodeIsValidButNo =>
      'The code is valid but no channel info was found on the relays yet. You can still follow; the channel name will update when the owner posts.';

  @override
  String get youAreAlreadyInThisGroup => 'You are already in this group.';

  @override
  String get youAlreadyHaveThisChannel => 'You already have this channel.';

  @override
  String get groupMessagesAreEncryptedWithThe =>
      'Group messages are encrypted with the group key';

  @override
  String get onlyTheChannelOwnerCanPost => 'Only the channel owner can post';

  @override
  String get couldNotCreateTheGroupPlease =>
      'Could not create the group. Please try again.';

  @override
  String get couldNotCreateTheChannelPlease =>
      'Could not create the channel. Please try again.';

  @override
  String get createGroup => 'Create group';

  @override
  String get createChannel => 'Create channel';

  @override
  String get groupName => 'Group name';

  @override
  String get channelName => 'Channel name';

  @override
  String get exampleProjectTeam => 'Example: Project team';

  @override
  String get exampleTeamNews => 'Example: Team news';

  @override
  String get everyoneYouAddGetsTheGroup =>
      'Everyone you add gets the group key in an encrypted private message. You can also send the group key to others after creating it.';

  @override
  String get description => 'Description';

  @override
  String get whatIsThisChannelAboutOptional =>
      'What is this channel about? (optional)';

  @override
  String get aboutPublicChannels => 'Public channels';

  @override
  String get onlyYouCanPostToThis => 'Only you can post to this channel.';

  @override
  String get anyoneWithTheChannelQrCode =>
      'Anyone with the channel QR code can follow and read it.';

  @override
  String get postsArePublicNotEncryptedLike =>
      'Posts are public, not encrypted like private messages.';

  @override
  String remove(Object name) {
    return 'Remove $name';
  }

  @override
  String get groupKeyCopied => 'Group key copied';

  @override
  String get channelCodeCopied => 'Channel code copied';

  @override
  String get hahaGroupKey => 'Haha group key';

  @override
  String get hahaChannel => 'Haha channel';

  @override
  String joinTheGroupOnHahaOr(Object roomName, Object link, Object shareCode) {
    return 'Join the group \"$roomName\" on Haha: $link\nOr enter the group key: $shareCode';
  }

  @override
  String followTheChannelOnHahaChannel(
    Object roomName,
    Object link,
    Object shareCode,
  ) {
    return 'Follow the channel \"$roomName\" on Haha: $link\nChannel code: $shareCode';
  }

  @override
  String get noAppToShareWithCopy =>
      'No app to share with. Copy the code and send it.';

  @override
  String get couldNotShareCopyTheCode =>
      'Could not share. Copy the code and send it.';

  @override
  String get shareKey => 'Share key';

  @override
  String get shareChannelCode => 'Share channel code';

  @override
  String get openGroup2 => 'Open group';

  @override
  String get openChannel2 => 'Open channel';

  @override
  String get groupKeyQrCode => 'Group key QR code';

  @override
  String get anyoneWithThisKeyCanAsk =>
      'Anyone with this key can ask to join the group; they read and send messages only after the owner admits them. Only send it to people you trust.';

  @override
  String get anyoneWhoScansThisCodeCan =>
      'Anyone who scans this code can follow the channel. Only you can post.';

  @override
  String get anyoneWhoScansThisCodeCan2 =>
      'Anyone who scans this code can follow the channel. Only the owner can post.';

  @override
  String get about => 'About';

  @override
  String get settings => 'Settings';

  @override
  String get privateMessagingOverNostr => 'Private messaging over Nostr';

  @override
  String get version100 => 'Version 1.0.0';

  @override
  String get aboutHaha => 'ABOUT HAHA';

  @override
  String get messagingOverTheInternet => 'Messaging over the Internet';

  @override
  String get messagesGoThroughTheNostrNetwork =>
      'Messages go through the Nostr network on the Internet. No own server, no Bluetooth.';

  @override
  String get privateGroupChats => 'Private group chats';

  @override
  String get createGroupsInviteFriendsWithThe =>
      'Create groups and add friends, or share the group key: the owner approves who joins. Group messages are encrypted.';

  @override
  String get endToEndEncryption => 'End-to-end encryption';

  @override
  String get privateMessagesAreEncryptedOnlyYou =>
      'Private messages are encrypted, only you and the receiver can read them.';

  @override
  String get noTracking => 'No tracking';

  @override
  String get noAccountNoPhoneNumberNo =>
      'No account, no phone number, no data collection.';

  @override
  String get howToUse => 'HOW TO USE';

  @override
  String get tapThePenButtonToWrite =>
      'Tap the pen button to write a new message';

  @override
  String get tapThePersonIconToSee => 'Tap the person icon to see your key';

  @override
  String get tapTheRedToResendA => 'Tap the red ! to resend a failed message';

  @override
  String get tapTheLogo3TimesTo => 'Tap the logo 3 times to delete all data';

  @override
  String get switchBackToHaha => 'Switch back to Haha?';

  @override
  String switchTo(Object label) {
    return 'Switch to $label?';
  }

  @override
  String onTheHomeScreenHahaWill(Object label, Object label2) {
    return 'On the home screen, Haha will show as \"$label\" with this icon. The old icon may disappear from the home screen: find \"$label2\" in the app list and drag it to the home screen.';
  }

  @override
  String get switchText => 'Switch';

  @override
  String switchedTo(Object label) {
    return 'Switched to $label';
  }

  @override
  String get couldNotChangeTheIconTry =>
      'Could not change the icon. Try again later.';

  @override
  String get changeHahaSNameAndIcon =>
      'Change Haha\'s name and icon on the home screen, so someone glancing at your phone does not see a messaging app. Inside, it is still Haha.';

  @override
  String get shownOnTheHomeScreenAs => 'Shown on the home screen as';

  @override
  String get notificationsAndAndroidSettingsAppsStill =>
      'Notifications and Android Settings > Apps still say \"Haha\". Deleting all data changes the icon back to Haha.';

  @override
  String get appIcon => 'App icon';

  @override
  String get youWillGetMessagesFilesAnd2 =>
      'You will get messages, files and invites from this person again. Messages they sent while blocked do not come back.';

  @override
  String unblocked(Object displayName) {
    return 'Unblocked $displayName';
  }

  @override
  String get keyBlocked => 'Key blocked';

  @override
  String get hahaIgnoresEveryMessageFileFriend =>
      'Haha ignores every message, file, friend request and group invite from blocked people, without telling them. A block stays when you delete the chat.';

  @override
  String get blockAKey => 'Block a key';

  @override
  String blocked2(Object peopleLength) {
    return 'BLOCKED ($peopleLength)';
  }

  @override
  String get nobodyBlocked => 'Nobody blocked.';

  @override
  String get thisIsNotANostrPublic => 'This is not a Nostr public key (npub…)';

  @override
  String get thisIsYourOwnKey => 'This is your own key';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get relaysInUse => 'Relays in use';

  @override
  String connectedToRelays(Object connectedCount, Object relaysLength) {
    return 'Connected to $connectedCount/$relaysLength relays';
  }

  @override
  String get lookingForNewRelays => 'Looking for new relays…';

  @override
  String get updatesItselfEveryWeek => 'Updates itself every week';

  @override
  String builtInRelays(Object builtInLength) {
    return 'Built-in relays ($builtInLength)';
  }

  @override
  String get noRelays => 'No relays';

  @override
  String yourRelays(Object mineLength, Object maxUserRelays) {
    return 'Your relays ($mineLength/$maxUserRelays)';
  }

  @override
  String foundRelays(Object foundLength) {
    return 'Found relays ($foundLength)';
  }

  @override
  String get lookingForFastRelaysOnNostr =>
      'Looking for fast relays on nostr.watch…';

  @override
  String get noRelayFasterThan1000Ms =>
      'No relay faster than 1000 ms found yet';

  @override
  String get hahaAlwaysUsesIts5Built =>
      'Haha always uses its 5 built-in relays so every Haha user can reach the others, and every week it adds relays that answer in under 1000 ms from nostr.watch. You can add up to 10 relays of your own (for example a private relay); they are always used and listed in your inbox list so others send you messages there. Haha connects to at least 5 and at most 20 relays.';

  @override
  String get theTorNetworkIsOnlyUsed =>
      'The Tor network is only used for relay connections (messages, groups, channels). Files go straight between the two phones (end-to-end encrypted), so the other phone sees your IP address; Haha asks before each file sent or received.';

  @override
  String get directConnectionToRelays => 'Direct connection to relays';

  @override
  String get throughTheTorNetworkRelaysCannot =>
      'Through the Tor network: relays cannot see your IP address';

  @override
  String get connectingToTheTorNetworkThe2 =>
      'Connecting to the Tor network… The first time can take a few minutes';

  @override
  String get cannotReachTheTorNetworkYet =>
      'Cannot reach the Tor network yet, Haha is trying again';

  @override
  String get throughTheTorNetwork => 'Through the Tor network';

  @override
  String get neverUpdated => 'Never updated';

  @override
  String lastTime(Object last) {
    return 'Last time: $last';
  }

  @override
  String nextTime(Object next) {
    return 'Next time: $next';
  }

  @override
  String get lastTimeNostrWatchCouldNot =>
      'Last time nostr.watch could not be read, backup relays were used';

  @override
  String relayAdded(Object host) {
    return 'Relay $host added';
  }

  @override
  String relayRemoved(Object host) {
    return 'Relay $host removed';
  }

  @override
  String get couldNotRemoveTheRelayTry =>
      'Could not remove the relay. Try again later.';

  @override
  String removeRelay(Object host) {
    return 'Remove relay $host';
  }

  @override
  String relaysAddedAlready(Object maxUserRelays) {
    return '$maxUserRelays relays added already';
  }

  @override
  String get addRelay => 'Add relay';

  @override
  String get removeARelayToAddAnother => 'Remove a relay to add another one';

  @override
  String get connected => 'Connected';

  @override
  String get connecting2 => 'Connecting';

  @override
  String get notConnected => 'Not connected';

  @override
  String get backup => 'Backup';

  @override
  String get appearance => 'APPEARANCE';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get language => 'LANGUAGE';

  @override
  String get appLanguage => 'App language';

  @override
  String get options => 'OPTIONS';

  @override
  String get keepTheRelayConnectionWhenThe =>
      'Keep the relay connection when the app is closed';

  @override
  String get hideMessageContentOnTheLock =>
      'Hide message content on the lock screen';

  @override
  String get torNetwork => 'Tor network';

  @override
  String get messagesGoThroughTorToHide =>
      'Messages go through Tor to hide your IP address. Haha asks before sending a file directly';

  @override
  String get disguiseAsNotepadWeatherCalendarOr =>
      'Disguise as Notepad, Weather, Calendar or Recorder';

  @override
  String showingAsOnTheHomeScreen(Object label) {
    return 'Showing as $label on the home screen';
  }

  @override
  String get nobodyBlockedBlockAKeyTo =>
      'Nobody blocked. Block a key to stop getting their messages';

  @override
  String notReceivingMessagesFilesAndInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return 'Not receiving messages, files and invites from $_temp0';
  }

  @override
  String get appPermissions => 'App permissions';

  @override
  String get checkTheNotificationAndBackgroundPermissions =>
      'Check the notification and background permissions again';

  @override
  String get status => 'STATUS';

  @override
  String get hahaPicksThemEveryWeekYou =>
      'Haha picks them every week, you can add your own relays';

  @override
  String get deleteAllData2 => 'Delete all data';

  @override
  String get sameAsTappingTheLogo3 =>
      'Same as tapping the logo 3 times. This cannot be undone.';

  @override
  String get connectingToTheTorNetwork => 'Connecting to the Tor network…';

  @override
  String get theFirstTimeCanTakeA => 'The first time can take a few minutes';

  @override
  String get cannotReachTheTorNetwork => 'Cannot reach the Tor network';

  @override
  String get hahaWillTryAgainByItself =>
      'Haha will try again by itself. Check Wi-Fi or mobile data';

  @override
  String get torIsHidingYourIpAddress => 'Tor is hiding your IP address';

  @override
  String get receivingMessagesOverTheNostrNetwork =>
      'Receiving messages over the Nostr network';

  @override
  String get connectingToTheNostrNetworkThrough =>
      'Connecting to the Nostr network through Tor';

  @override
  String get connectingToTheNostrNetwork => 'Connecting to the Nostr network';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get checkWiFiOrMobileData => 'Check Wi-Fi or mobile data';

  @override
  String get yourSecretKeyYourIdentityAll =>
      'Your secret key (your identity), all chats, groups, channels, the files saved in Download/Haha and every setting on this phone will be deleted. Haha goes back to a fresh install. This cannot be undone.';

  @override
  String get torIsReady => 'Tor is ready';

  @override
  String get connectingToTheTorNetwork2 => 'Connecting to the Tor network';

  @override
  String get waitingForTor => 'Waiting for Tor';

  @override
  String get openSourcePrivateDecentralized =>
      'Open source  ·  Private  ·  Decentralized';

  @override
  String get removeThisRelay => 'Remove this relay?';

  @override
  String hahaWillDisconnectFromAndRemove(Object host) {
    return 'Haha will disconnect from $host and remove this relay from your inbox list. Messages still go through the other relays.';
  }

  @override
  String get removeRelay2 => 'Remove relay';

  @override
  String get couldNotCheckTheRelayTry =>
      'Could not check the relay. Try again later.';

  @override
  String get couldNotAddTheRelayTry =>
      'Could not add the relay. Try again later.';

  @override
  String get thisRelayDoesNotAcceptMessages =>
      'This relay does not accept messages from people who are not signed in (private, paid or members-only relay). Only add it if the relay accepts your key, otherwise messages will not go through it.';

  @override
  String get checkingTheRelay => 'Checking the relay…';

  @override
  String get typeTheAddressInAnyForm =>
      'Type the address in any form (relay.example.com, wss://…, ws://10.0.2.2:7000…). Haha first tries to connect and send a test event, and only adds relays it could reach. Relays you add are always used and listed in your inbox list, so others send you messages there.';

  @override
  String get addAnyway => 'Add anyway';

  @override
  String get checkAndAdd => 'Check and add';

  @override
  String get theFileChangedWhileItWas =>
      'The file changed while it was being encrypted';

  @override
  String get theEncryptedFileWasCutShort => 'The encrypted file was cut short';

  @override
  String get theEncryptedFileIsDamagedOr =>
      'The encrypted file is damaged or the key is wrong';

  @override
  String get theEncryptedFileIsTooShort => 'The encrypted file is too short';

  @override
  String get notAHahaFile => 'Not a Haha file';

  @override
  String unsupportedFileVersion(Object magicLength) {
    return 'Unsupported file version: $magicLength';
  }

  @override
  String invalidChunkSize(Object chunkSize) {
    return 'Invalid chunk size: $chunkSize';
  }

  @override
  String get attachment => 'Attachment';

  @override
  String file2(Object fileName) {
    return 'File: $fileName';
  }

  @override
  String get signalTooLong => 'Signal too long';

  @override
  String get thisIsYourOwnKey2 => 'This is your own key';

  @override
  String get emptyMessage => 'Empty message';

  @override
  String get messageTooLong => 'Message too long';

  @override
  String get theFileIsNotReadyTo => 'The file is not ready to send';

  @override
  String get fileInformationTooLong => 'File information too long';

  @override
  String get theProxySentUnexpectedDataBefore =>
      'The proxy sent unexpected data before TLS';

  @override
  String get tlsHandshakeTimedOut => 'TLS handshake timed out';

  @override
  String get invalidAddress => 'Invalid address';

  @override
  String get hostNameTooLong => 'Host name too long';

  @override
  String get invalidCircuitIsolationKey => 'Invalid circuit isolation key';

  @override
  String get proxyTimedOut => 'Proxy timed out';

  @override
  String get theProxyIsNotSocks5 => 'The proxy is not SOCKS5';

  @override
  String get theProxyRefusedTheLoginMethod =>
      'The proxy refused the login method';

  @override
  String get theProxyWantsAPassword => 'The proxy wants a password';

  @override
  String get theProxyRefusedTheLogin => 'The proxy refused the login';

  @override
  String get theProxyChoseAnUnsupportedLogin =>
      'The proxy chose an unsupported login method';

  @override
  String get badSocks5Reply => 'Bad SOCKS5 reply';

  @override
  String get generalProxyError => 'General proxy error';

  @override
  String get theProxyDoesNotAllowThe =>
      'The proxy does not allow the connection';

  @override
  String get networkUnreachable => 'Network unreachable';

  @override
  String get hostUnreachable => 'Host unreachable';

  @override
  String get connectionRefusedByTheHost => 'Connection refused by the host';

  @override
  String get connectionThroughTorTimedOut => 'Connection through Tor timed out';

  @override
  String get theProxyDoesNotSupportThe =>
      'The proxy does not support the command';

  @override
  String get theProxyDoesNotSupportThe2 =>
      'The proxy does not support the address type';

  @override
  String theProxyReturnedError(Object code) {
    return 'The proxy returned error $code';
  }

  @override
  String proxyConnectionError(Object error) {
    return 'Proxy connection error: $error';
  }

  @override
  String get theProxyClosedTheConnection => 'The proxy closed the connection';

  @override
  String get nostrwatchexceptionNostrWatchDidNotAnswer =>
      'NostrWatchException: nostr.watch did not answer';

  @override
  String get enterARelayAddress => 'Enter a relay address.';

  @override
  String get theRelayAddressIsTooLong => 'The relay address is too long.';

  @override
  String get theRelayAddressMustStartWith =>
      'The relay address must start with wss://, ws://, https:// or http://.';

  @override
  String get invalidRelayAddressExampleWssRelay =>
      'Invalid relay address. Example: wss://relay.example.com or ws://10.0.2.2:7000';

  @override
  String get thisRelayIsAlreadyBuiltInto =>
      'This relay is already built into Haha.';

  @override
  String get youAlreadyAddedThisRelay => 'You already added this relay.';

  @override
  String youCanAddAtMostRelays(Object maxUserRelays) {
    return 'You can add at most $maxUserRelays relays.';
  }

  @override
  String get groupNotFound => 'Group not found';

  @override
  String aGroupHasAtMostMembers(Object maxGroupMembers) {
    return 'A group has at most $maxGroupMembers members';
  }

  @override
  String get giveTheChannelAName => 'Give the channel a name';

  @override
  String get invalidChannelCode => 'Invalid channel code';

  @override
  String get thisIsYourOwnPublicKey2 =>
      'This is your own public key, not a channel code';

  @override
  String get channel => 'Channel';

  @override
  String get notAChannel => 'Not a channel';

  @override
  String get giveTheGroupAName => 'Give the group a name';

  @override
  String get theGroupKeyDoesNotMatch => 'The group key does not match';

  @override
  String get notAGroup => 'Not a group';

  @override
  String get groupOrChannelNotFound => 'Group or channel not found';

  @override
  String get aMember => 'A member';

  @override
  String get aMember2 => 'a member';

  @override
  String get you2 => 'you';

  @override
  String get youCreatedTheGroup => 'You created the group';

  @override
  String get youJoinedTheGroupWithThe =>
      'You joined the group with the group key';

  @override
  String addedYouToTheGroup(Object actor) {
    return '$actor added you to the group';
  }

  @override
  String joinedTheGroup(Object actor) {
    return '$actor joined the group';
  }

  @override
  String leftTheGroup(Object actor) {
    return '$actor left the group';
  }

  @override
  String andOthers(Object join, int namesLength) {
    String _temp0 = intl.Intl.pluralLogic(
      namesLength,
      locale: localeName,
      other: '$namesLength others',
      one: '1 other',
    );
    return '$join and $_temp0';
  }

  @override
  String added(Object actor, Object shown) {
    return '$actor added $shown';
  }

  @override
  String get youCreatedTheChannelOnlyYou =>
      'You created the channel · only you can post';

  @override
  String get youAreFollowingThisChannel => 'You are following this channel';

  @override
  String get couldNotOpenTheFilePicker => 'Could not open the file picker.';

  @override
  String get onlyFriendsCanSendEachOther3 =>
      'Only friends can send each other files. Add them as a friend first.';

  @override
  String get invalidReceiver => 'Invalid receiver.';

  @override
  String get theOriginalFileIsGoneCancel =>
      'The original file is gone. Cancel this message and pick the file again.';

  @override
  String get noIdentityYet => 'No identity yet.';

  @override
  String get thisFileWasSentThroughThe =>
      'This file was sent through the old file host service, Haha cannot download it any more.';

  @override
  String get thisFileIsBeingSaved => 'This file is being saved.';

  @override
  String get messageNotFound => 'Message not found.';

  @override
  String get theFileHasNotFinishedDownloading =>
      'The file has not finished downloading.';

  @override
  String get theFileWasRemovedFromThe =>
      'The file was removed from the cache, Haha will get it again when the sender\'s phone opens Haha.';

  @override
  String get thisPhoneNoLongerHasA =>
      'This phone no longer has a copy of this file.';

  @override
  String get couldNotWriteToThePhone =>
      'Could not write to the phone\'s storage. Check the free space.';

  @override
  String get couldNotDecryptTheFileIt =>
      'Could not decrypt the file: it is damaged or was not sent to you.';

  @override
  String get noIdentityToSendMessagesYet => 'No identity to send messages yet';

  @override
  String get youHaveANewMessage => 'You have a new message';

  @override
  String get theTorNetworkIsNotReady =>
      'The Tor network is not ready. Try again later.';

  @override
  String get noIdentityToUseGroupsAnd =>
      'No identity to use groups and channels yet';

  @override
  String get youWillAlsoNoLongerBe => 'You will also no longer be friends. ';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'English';

  @override
  String get qrAddFriend => 'Add friend';

  @override
  String get qrAcceptFriend => 'Accept friend request';

  @override
  String qrAddFriendQuestion(Object name, Object name2) {
    return 'Add $name as a friend? Haha will send a friend request and tell $name2 that you confirmed their key. Once they accept, you can send files straight to each other.';
  }

  @override
  String qrAcceptFriendQuestion(Object name) {
    return '$name sent you a friend request. Accept so you can send files straight to each other?';
  }

  @override
  String qrAlreadyFriends(Object name) {
    return 'You and $name are already friends.';
  }

  @override
  String qrRequestPending(Object name) {
    return 'You already sent a friend request, waiting for $name to accept.';
  }

  @override
  String get qrAddFriendFailed =>
      'Could not send the friend request. Please try again.';

  @override
  String get groupNotMember =>
      'The group owner has not admitted you to this group yet';

  @override
  String get groupOwnerOnly => 'Only the group owner can do this';

  @override
  String get groupCannotRemoveSelf =>
      'The owner cannot remove themselves from the group';

  @override
  String get lineRequestedMe =>
      'You asked to join, waiting for the owner\'s approval';

  @override
  String lineRequest(Object actor) {
    return '$actor asks to join the group';
  }

  @override
  String lineApprovedMe(Object actor) {
    return '$actor admitted you to the group';
  }

  @override
  String lineDeclinedMe(Object actor) {
    return '$actor declined your request to join';
  }

  @override
  String lineRemovedMe(Object actor) {
    return '$actor removed you from the group';
  }

  @override
  String lineRemoved(Object actor, Object shown) {
    return '$actor removed $shown from the group';
  }

  @override
  String lineRekey(Object actor) {
    return '$actor changed the group key';
  }

  @override
  String get lineRekeyMe => 'You changed the group key';

  @override
  String get lineDissolvedMe => 'You deleted the group';

  @override
  String lineDissolved(String actor) {
    return '$actor deleted the group';
  }

  @override
  String get roomDissolvedSubtitle => 'Private group · deleted';

  @override
  String get roomDissolvedBanner =>
      'This group was deleted. Old messages stay on your phone, but no one can send any more.';

  @override
  String get deleteGroupForEveryone => 'Delete group for everyone';

  @override
  String get deleteGroupForEveryoneSubtitle =>
      'Messages stay on each person\'s phone';

  @override
  String get deleteGroupQuestion => 'Delete the group for everyone?';

  @override
  String get deleteGroupMessage =>
      'No one can send to the group any more. Haha asks the relays to delete the group\'s data; messages stay on each member\'s phone. This cannot be undone.';

  @override
  String get groupDeleted => 'Group deleted';

  @override
  String get theOwner => 'The owner';

  @override
  String get roomPendingBanner =>
      'Waiting for the owner\'s approval. You cannot read or send messages in this group yet.';

  @override
  String get roomDeclinedBanner =>
      'The owner declined your request to join. You can delete this group from your phone.';

  @override
  String get roomRemovedBanner =>
      'You were removed from this group. Old messages stay on your phone, but you cannot send any more.';

  @override
  String roomRequestsBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people asked',
      one: '1 person asked',
    );
    return '$_temp0 to join · Tap to review';
  }

  @override
  String roomJoinRequests(int count) {
    return 'Join requests · $count';
  }

  @override
  String get roomApprove => 'Approve';

  @override
  String get roomDecline => 'Decline';

  @override
  String get roomRemoveMember => 'Remove from group';

  @override
  String roomRemoveMemberQuestion(Object name) {
    return 'Remove $name from the group?';
  }

  @override
  String roomRemoveMemberMessage(Object name) {
    return 'The group gets a new key, sent privately to the remaining members. $name can no longer read new messages.';
  }

  @override
  String get roomRotateKey => 'Change group key';

  @override
  String roomRotateKeySubtitle(Object epoch) {
    return 'Make a new key and send it privately to every member · Key $epoch';
  }

  @override
  String get roomRotateKeyQuestion => 'Change the group key?';

  @override
  String get roomRotateKeyMessage =>
      'Haha makes a new group key and sends it privately to each member. The old key and old QR code no longer let anyone in. Haha also does this by itself every 24 hours.';

  @override
  String get roomKeyChanged => 'Group key changed';

  @override
  String roomMemberRemoved(Object name) {
    return '$name removed from the group';
  }

  @override
  String roomRequestApproved(Object name) {
    return '$name admitted to the group';
  }

  @override
  String roomRequestDeclined(Object name) {
    return '$name declined';
  }

  @override
  String get roomActionFailed => 'That did not work. Please try again.';

  @override
  String get joinRequestSent =>
      'Request sent. You can read and send messages once the owner admits you.';

  @override
  String get roomPendingSubtitle => 'Private group · waiting for approval';

  @override
  String get roomDeclinedSubtitle => 'Private group · declined';

  @override
  String get roomRemovedSubtitle => 'Private group · removed';

  @override
  String get deleteGroupFromPhone => 'Delete group from phone';

  @override
  String get mediaPlayVideo => 'Play video';

  @override
  String get mediaPlayAudio => 'Play audio';

  @override
  String get mediaPlay => 'Play';

  @override
  String get mediaPause => 'Pause';

  @override
  String mediaPreparing(Object percent) {
    return 'Decrypting $percent%';
  }

  @override
  String get mediaNotReady => 'The file is not ready to play yet.';

  @override
  String get mediaCannotPlay => 'Cannot play this file.';

  @override
  String get noRouteWhy => 'Why no direct connection?';

  @override
  String get noRouteTitle => 'No direct connection yet';

  @override
  String get noRouteBody =>
      'Haha only sends files straight between the two phones, through no server that holds or forwards the data. This time both networks block incoming connections (symmetric NAT or carrier NAT), so there is no direct path yet.\n\nHaha tries again when the network changes and every 5 minutes. You can help by using another Wi-Fi or mobile data, turning on IPv6 on the router, turning on UPnP on a home router, or putting both phones on the same Wi-Fi.';

  @override
  String get replyMissing => 'The original message is not on this phone';

  @override
  String get actionReply => 'Reply';

  @override
  String replyingTo(Object name) {
    return 'Replying to $name';
  }

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String reactionsLabel(Object emoji, Object count) {
    return '$emoji $count';
  }

  @override
  String reactWith(Object emoji) {
    return 'React with $emoji';
  }

  @override
  String get lockBiometricReason => 'Unlock Haha';

  @override
  String get lockWrongPin => 'Wrong PIN. Try again.';

  @override
  String lockTooManyTries(Object seconds) {
    return 'Too many wrong tries. Try again in $seconds s.';
  }

  @override
  String get lockEnterPin => 'Enter your Haha PIN';

  @override
  String get lockUseBiometric => 'Unlock with fingerprint or face';

  @override
  String lockDigitsEntered(Object count) {
    return '$count of 6 digits entered';
  }

  @override
  String get lockDelete => 'Delete digit';

  @override
  String get lockPinsDiffer => 'The two PINs differ. Choose the PIN again.';

  @override
  String get lockSetPinTitle => 'App lock PIN';

  @override
  String get lockChoosePin => 'Choose a 6-digit PIN';

  @override
  String get lockRepeatPin => 'Enter the PIN again';

  @override
  String get lockConfirmTitle => 'Confirm your PIN';

  @override
  String get security => 'SECURITY';

  @override
  String get settingsAppLock => 'App lock';

  @override
  String get settingsAppLockSubtitle =>
      'Ask for a 6-digit PIN when Haha opens and after 30 seconds away';

  @override
  String get settingsChangePin => 'Change PIN';

  @override
  String get settingsBiometric => 'Unlock with fingerprint / face';

  @override
  String get settingsBiometricSubtitle => 'The PIN still works';

  @override
  String get settingsBiometricMissing =>
      'No fingerprint or face set up on this phone';

  @override
  String get settingsScreenshotBlock => 'Block screenshots';

  @override
  String get settingsScreenshotBlockSubtitle =>
      'No screenshots or screen recording of Haha; content hidden in Recent apps';

  @override
  String get lockOn => 'App lock on';

  @override
  String get lockOff => 'App lock off';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String get latencyNone => 'no answer';

  @override
  String latencyMs(Object ms) {
    return '$ms ms';
  }

  @override
  String get notifMarkRead => 'Mark as read';

  @override
  String get notifReply => 'Reply';

  @override
  String get notifReplyHint => 'Message...';

  @override
  String get nativeChannelMessages => 'Messages';

  @override
  String get nativeChannelMessagesDescription =>
      'Notifications for new messages';

  @override
  String get nativeChannelKeepAlive => 'Background';

  @override
  String get nativeChannelKeepAliveDescription =>
      'Keeps the connection to receive messages when the app is closed';

  @override
  String get nativeKeepAlive =>
      'Haha is running in the background to receive messages';

  @override
  String permissionStateOn(Object name) {
    return '$name: on';
  }

  @override
  String permissionStateOff(Object name) {
    return '$name: off';
  }

  @override
  String fileMessageText(Object fileName) {
    return 'File $fileName, sent directly through Haha';
  }

  @override
  String get colorTheme => 'Color theme';

  @override
  String get colorThemeHahaBlue => 'Haha blue (default)';

  @override
  String get colorThemeCustomSolid => 'Custom solid color';

  @override
  String get colorThemeCustomGradient => 'Custom gradient';

  @override
  String get colorThemeIntro =>
      'Pick one solid color or a gradient for buttons, links, your message bubbles and the chat background. Light or dark is still chosen in Settings.';

  @override
  String get colorThemeSolid => 'Solid color';

  @override
  String get colorThemeGradient => 'Gradient';

  @override
  String get colorThemePreview => 'Preview';

  @override
  String get colorThemePreviewIncoming => 'Hi! How is the new color?';

  @override
  String get colorThemePreviewOutgoing => 'Looks great, I like it!';

  @override
  String get colorThemePreviewButton => 'Main button';

  @override
  String get colorThemePresets => 'Presets';

  @override
  String get colorThemeCustom => 'Custom';

  @override
  String get colorThemeColors => 'Colors';

  @override
  String colorThemeColorN(Object n) {
    return 'Color $n';
  }

  @override
  String get colorThemeAddColor => 'Add a color';

  @override
  String colorThemeRemoveColor(Object n) {
    return 'Remove color $n';
  }

  @override
  String get colorThemeDirection => 'Gradient direction';

  @override
  String get gradientDiagonal => 'Diagonal down';

  @override
  String get gradientHorizontal => 'Horizontal';

  @override
  String get gradientVertical => 'Vertical';

  @override
  String get gradientDiagonalUp => 'Diagonal up';

  @override
  String get colorThemeReset => 'Back to the default color';

  @override
  String get colorPickerTitle => 'Pick a color';

  @override
  String get colorPickerHue => 'Hue';

  @override
  String get colorPickerSaturation => 'Saturation';

  @override
  String get colorPickerBrightness => 'Brightness';

  @override
  String get colorPickerHex => 'Color code (hex)';

  @override
  String get colorPickerHexInvalid => 'Type 6 hex digits, for example 2AABEE';

  @override
  String get colorPickerAdjusted =>
      'This color is too light or too dark, so it is adjusted a little to keep white text readable.';

  @override
  String get themeBlue => 'Blue';

  @override
  String get themeIndigo => 'Indigo';

  @override
  String get themePurple => 'Purple';

  @override
  String get themePink => 'Pink';

  @override
  String get themeRed => 'Red';

  @override
  String get themeOrange => 'Orange';

  @override
  String get themeGreen => 'Green';

  @override
  String get themeTeal => 'Teal';

  @override
  String get themeSlate => 'Slate';

  @override
  String get themeHahaSky => 'Haha sky';

  @override
  String get themeViolet => 'Violet';

  @override
  String get themeSunset => 'Sunset';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeBerry => 'Berry';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeNight => 'Night';

  @override
  String colorThemeInUse(Object name) {
    return 'In use: $name';
  }

  @override
  String get aboutPublicChannelsText =>
      'Post for everyone who follows with the channel code. Only the owner posts, and posts do not expire.';

  @override
  String get aboutDirectFiles => 'Files straight between phones';

  @override
  String get aboutDirectFilesText =>
      'Files of any type and size go straight between two friends\' phones, through no server.';

  @override
  String get tipHoldMessage => 'Press and hold a message to reply or react';

  @override
  String lockTooManyTriesMinutes(Object minutes) {
    return 'Too many wrong tries. Try again in $minutes min.';
  }
}
