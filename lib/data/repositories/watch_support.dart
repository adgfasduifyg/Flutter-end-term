import 'dart:async';

import '../local/at_rest_cipher.dart';
import '../../l10n/l10n.dart';

/// Module 4: the watch helper and decrypted-text cache of
/// `isar_chat_repository.dart`, shared with the group and channel
/// repository (same behavior; the private chat code keeps its own copy).

/// Runs [load] at once and again after changes. Changes that arrive while
/// a load runs are merged into one more load, so a burst of writes does
/// not queue a full reload for each. The Isar watcher is only registered
/// while someone listens and is stopped at once on cancel; [load] is told
/// through its argument when the listener is gone.
Stream<T> watchChanges<T>(
  Stream<void> Function() changes,
  Future<T> Function(bool Function() cancelled) load,
) {
  StreamSubscription<void>? sub;
  var cancelled = false;
  var loading = false;
  var changedAgain = false;
  late final StreamController<T> controller;
  bool isCancelled() => cancelled;

  Future<void> run() async {
    loading = true;
    try {
      do {
        changedAgain = false;
        try {
          final value = await load(isCancelled);
          if (!cancelled && !controller.isClosed) controller.add(value);
        } catch (error, stack) {
          if (!cancelled && !controller.isClosed) controller.addError(error, stack);
        }
      } while (changedAgain && !cancelled);
    } finally {
      loading = false;
    }
  }

  controller = StreamController<T>(
    onListen: () {
      sub = changes().listen(
        (_) {
          if (loading) {
            changedAgain = true;
          } else {
            unawaited(run());
          }
        },
        onError: controller.addError,
        onDone: controller.close,
      );
    },
    onPause: () => sub?.pause(),
    onResume: () => sub?.resume(),
    onCancel: () {
      cancelled = true;
      return sub?.cancel();
    },
  );
  return controller.stream;
}

/// Texts one watch stream already decrypted, by row id. A row is decrypted
/// again only when its ciphertext or the at-rest key changed: pure-Dart
/// AES-GCM costs about 0.1 ms for a short text and much more for a long
/// one, so decrypting a whole long chat on every tick froze the screen.
class CipherTextCache {
  CipherTextCache(this._cipher, {String? placeholder})
    : _placeholder = placeholder; // ignore: prefer_initializing_formals

  final AtRestCipher _cipher;
  final String? _placeholder;
  Map<int, _CachedCipherText> _texts = <int, _CachedCipherText>{};

  /// Longest run of decryption before frames get a chance to be drawn.
  static const Duration _slice = Duration(milliseconds: 6);

  /// The text of each row, in order: null where [cipherOf] gives null, the
  /// placeholder where the ciphertext cannot be decrypted. Rows that are no
  /// longer listed are forgotten. Stops early (with a partial result) once
  /// [cancelled] returns true.
  Future<List<String?>> decryptAll<R>(
    List<R> rows,
    int Function(R row) idOf,
    List<int>? Function(R row) cipherOf,
    bool Function() cancelled,
  ) async {
    final keyVersion = _cipher.keyVersion;
    final next = <int, _CachedCipherText>{};
    final texts = List<String?>.filled(rows.length, null);
    final slice = Stopwatch()..start();
    for (var i = 0; i < rows.length; i++) {
      final cipherText = cipherOf(rows[i]);
      if (cipherText == null) continue;
      final id = idOf(rows[i]);
      final cached = _texts[id];
      if (cached != null && cached.keyVersion == keyVersion && cached.sameCipher(cipherText)) {
        texts[i] = cached.text;
        next[id] = cached;
        continue;
      }
      final text = _decryptOrPlaceholder(cipherText);
      texts[i] = text;
      next[id] = _CachedCipherText(cipherText, text, keyVersion);
      if (slice.elapsed > _slice) {
        await Future<void>.delayed(Duration.zero);
        if (cancelled()) return texts;
        slice.reset();
      }
    }
    _texts = next;
    return texts;
  }

  String _decryptOrPlaceholder(List<int> data) {
    try {
      return _cipher.decryptText(data);
    } on FormatException {
      return _placeholder ?? l10n.couldNotDecryptThisMessage;
    }
  }
}

class _CachedCipherText {
  _CachedCipherText(this.cipherText, this.text, this.keyVersion);

  final List<int> cipherText;
  final String text;
  final int keyVersion;

  bool sameCipher(List<int> other) {
    if (other.length != cipherText.length) return false;
    for (var i = 0; i < other.length; i++) {
      if (other[i] != cipherText[i]) return false;
    }
    return true;
  }
}
