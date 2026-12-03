import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/dialog_insets.dart';
import '../domain/friend_models.dart';
import 'app_routes.dart';
import 'app_scope.dart';
import '../l10n/l10n.dart';

/// App-level actions shared by several features.
class AppActions {
  AppActions._();

  /// Called when the last permission step is done (or skipped): creates the
  /// identity, marks onboarding completed, starts messaging and, if allowed,
  /// the background service, then opens the chat list.
  static Future<void> completeOnboarding(BuildContext context) async {
    final s = AppScope.of(context);
    final navigator = Navigator.of(context);
    await s.identity.createIdentityIfMissing();
    await s.settings.setOnboardingCompleted(true);
    await s.messaging.start();
    unawaited(s.files.start());
    await startBackgroundIfAllowed(s);
    navigator.pushNamedAndRemoveUntil(AppRoutes.chats, (_) => false);
  }

  /// Starts the foreground service when background mode is on and the battery
  /// exemption is granted (otherwise Android may stop it anyway).
  static Future<void> startBackgroundIfAllowed(AppServices s) async {
    if (!s.settings.backgroundEnabled.value) return;
    try {
      await s.background.start();
    } catch (_) {
      // The app still works in the foreground without the service.
    }
  }

  /// Module 3: the user scanned [peer]'s QR code, or turned on "Đã xác minh"
  /// in the profile sheet. Creates the chat if needed (with [localName] for a
  /// new contact), marks the key verified and sends the key confirmation, so
  /// the other phone shows "... đã xác nhận khoá của bạn". The confirmation
  /// is stored first and sent in the background (it waits for a connection).
  static Future<void> confirmContactKey(AppServices s, String peer, {String? localName}) async {
    await s.chats.ensureContact(peer, localName: localName);
    await s.chats.setVerified(peer, true);
    await s.messaging.sendKeyConfirmation(peer);
  }

  /// Module 3 + 6: "Kết bạn" on the popup shown after scanning a person's QR
  /// code. Creates the chat if needed, confirms the key once (marks it
  /// verified and sends the kind 1815 notice) and sends a friend request,
  /// or accepts theirs when they asked first (the engine turns a request
  /// into an accept then). Nothing is sent to a blocked person.
  static Future<void> addFriendFromQr(AppServices s, String peer) async {
    await s.chats.ensureContact(peer);
    final contact = await s.chats.watchContact(peer).first;
    if (contact?.isBlocked ?? false) return;
    if (!(contact?.isVerified ?? false)) {
      await s.chats.setVerified(peer, true);
      await s.messaging.sendKeyConfirmation(peer);
    }
    final state = contact?.friendState ?? FriendState.none;
    if (state == FriendState.none || state == FriendState.requestReceived) {
      await s.messaging.sendFriendRequest(peer);
    }
  }

  /// Panic wipe, bitchat style (19/11/2026; bitchat:
  /// `ChatViewModel.panicClearAllData`). Triggered by tapping the Haha logo
  /// 3 times, or by "Xoá toàn bộ dữ liệu" in Settings.
  ///
  /// 1. [confirm]: asks "Xoá toàn bộ dữ liệu?" first, like bitchat Android's
  ///    `panic_confirm` dialog, so a stray triple tap does not erase
  ///    everything. Settings passes false (it already asked); the startup
  ///    slides pass false too (before onboarding there is nothing to lose
  ///    and that tap only repeats a wipe that failed).
  /// 2. Stops every way data comes in or goes out (files, messaging, the
  ///    background service, notifications), then deletes everything
  ///    (`DataWipeServiceImpl.wipeEverything`): database rows and free
  ///    pages, both secret keys, settings, files, QR images, Tor data,
  ///    relays.
  /// 3. Complete: like bitchat, a **new identity** is made at once (new key
  ///    pair; the nickname is gone, so the new anonymous name "anon####"
  ///    is shown), messaging starts again with it and the empty chat list
  ///    opens, with "Đã xoá toàn bộ dữ liệu. Đã tạo danh tính mới." The
  ///    old key, its chats and contacts are gone; the user does not have to
  ///    go through the startup slides again (Android keeps the permissions).
  /// 4. Incomplete (a step failed): privacy before availability, like
  ///    bitchat, which keeps its transports stopped when the conversation
  ///    database could not be erased. Nothing is restarted, no new identity
  ///    is made, the startup screens open and "Xoá chưa hoàn tất…" tells the
  ///    user to triple-tap again; a key left behind is wiped again at the
  ///    next launch (`HahaApp.resolveInitialRoute`, onboarding not done).
  ///    bitchat also reports the result: in a duress moment "did it work?"
  ///    must not be a guess.
  static Future<void> panicWipe(BuildContext context, {bool confirm = true}) async {
    final s = AppScope.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (confirm && !await _confirmPanicWipe(context)) return;
    final onboarded = s.settings.onboardingCompleted;
    var complete = true;
    try {
      await s.wipe.wipeEverything();
    } catch (_) {
      // Every step still ran (each is best effort); something is left.
      complete = false;
    }
    // 28/11/2026: Haha is left as newly installed: no identity, default
    // settings (language, colours, icon, lock), and the first startup slide.
    // A new identity is made when the user finishes onboarding again.
    // Before onboarding nothing was set up yet: a failure stays silent on
    // the startup slides already on screen.
    if (!onboarded) {
      if (complete) navigator.pushNamedAndRemoveUntil(AppRoutes.startup, (_) => false);
      return;
    }
    navigator.pushNamedAndRemoveUntil(AppRoutes.startup, (_) => false);
    messenger?.showSnackBar(
      SnackBar(
        content: Text(complete ? l10n.allDataWasDeletedANew : l10n.wipeNotCompleteSomeDataMay),
        // Above the start button of the first startup slide.
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      ),
    );
  }

  /// bitchat Android's panic confirmation ("Wipe all data?").
  static Future<bool> _confirmPanicWipe(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        insetPadding: dialogInsetPadding(dialogContext),
        title: Text(l10n.deleteAllData),
        content: Text(l10n.yourIdentityKeysMessagesAndFiles),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const Key('panic-wipe-confirm'),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    return ok == true;
  }
}
