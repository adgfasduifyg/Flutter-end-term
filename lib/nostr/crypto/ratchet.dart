import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../keys.dart';
import 'haha_cipher.dart';
import 'hex.dart';
import 'ml_kem.dart';
import 'schnorr.dart';
import 'secp256k1.dart';

/// 28/11/2026: forward secrecy for HaHa's private chats.
///
/// **PQXDH** (Signal's post-quantum extended triple Diffie-Hellman, revision
/// 3) sets up a session, and the **Double Ratchet** (Signal spec, revision 4)
/// then gives every message its own key. HaHa adapts both to Nostr:
///
/// - Diffie-Hellman runs on secp256k1 (the curve of Nostr keys; the shared
///   value is the x coordinate, [HahaCipher.sharedX]). The identity key is
///   the user's Nostr key.
/// - The post-quantum KEM is ML-KEM-768 ([MlKem768]).
/// - Every user publishes a [PrekeyBundle] (a signed prekey and a signed
///   ML-KEM prekey) as a replaceable Nostr event signed by the identity key,
///   rotated daily (user request of 28/11/2026). There are no one-time prekeys: a public relay cannot
///   hand each one out only once.
/// - Messages are encrypted with the HaHa cipher (XChaCha20-Poly1305 with
///   256-4096 bytes of random padding) under the per-message key, with the
///   session's identity keys and the ratchet header as associated data.
///
/// PQXDH, initiator A with B's bundle:
/// `DH1 = DH(IK_A, SPK_B), DH2 = DH(EK_A, IK_B), DH3 = DH(EK_A, SPK_B),
/// (CT, SS) = ML-KEM-768.Encaps(PQSPK_B),
/// SK = HKDF-SHA256(salt = 0^32, ikm = 0xFF^32 | DH1 | DH2 | DH3 | SS,
/// info = "HaHa_PQXDH_secp256k1_SHA-256_ML-KEM-768")`.
///
/// Each session also yields a per-contact inbox secret: both phones derive
/// from it the "receive key" each of them uses that UTC day for this one
/// contact ([inboxKey]), so wraps are no longer addressed to the npub.
class Ratchet {
  Ratchet._();

  /// Most message keys kept for messages that have not arrived yet (out of
  /// order or lost) in one receiving chain.
  static const int maxSkip = 1000;

  static const String _pqxdhInfo = 'HaHa_PQXDH_secp256k1_SHA-256_ML-KEM-768';
  static final Uint8List _ff = Uint8List.fromList(List<int>.filled(32, 0xff));
  static final Uint8List _zeros = Uint8List(32);

  /// Starts a session with [peer]'s [bundle] (we are the initiator, A).
  /// Throws [ArgumentError] for a bundle that is not [peer]'s or is broken.
  static RatchetSession initiate({
    required NostrKeyPair me,
    required PrekeyBundle bundle,
    int? nowSeconds,
  }) {
    final ek = NostrKeyPair.generate();
    final dh1 = HahaCipher.sharedX(me.privateKeyHex, bundle.signedPrekey);
    final dh2 = HahaCipher.sharedX(ek.privateKeyHex, bundle.identity);
    final dh3 = HahaCipher.sharedX(ek.privateKeyHex, bundle.signedPrekey);
    final kem = MlKem768.encapsulate(bundle.pqPrekey);
    final sk = _hkdf(
      _zeros,
      concatBytes(<List<int>>[_ff, dh1, dh2, dh3, kem.sharedSecret]),
      _pqxdhInfo,
      32,
    );
    final dhs = NostrKeyPair.generate();
    final (rk, cks) = _kdfRk(sk, HahaCipher.sharedX(dhs.privateKeyHex, bundle.signedPrekey));
    final now = nowSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return RatchetSession._(
      id: Hex.encode(Schnorr.randomBytes(16)),
      peer: bundle.identity,
      initiator: true,
      ad: Uint8List.fromList(<int>[...Hex.decode(me.publicKeyHex), ...Hex.decode(bundle.identity)]),
      rk: rk,
      dhs: dhs,
      dhr: bundle.signedPrekey,
      cks: cks,
      ckr: null,
      ns: 0,
      nr: 0,
      pn: 0,
      inbox: _hkdf(_zeros, sk, 'haha-inbox-v1', 32),
      init: RatchetInit(
        ephemeral: ek.publicKeyHex,
        kemCiphertext: kem.ciphertext,
        signedPrekeyId: bundle.signedPrekeyId,
        pqPrekeyId: bundle.pqPrekeyId,
      ),
      confirmed: false,
      createdAt: now,
      lastUsedAt: now,
      skipped: <String, _Skipped>{},
    );
  }

  /// Answers [init] from [peer] (we are the responder, B), with our own
  /// prekeys [prekeys]. Throws [ArgumentError] when the prekeys it names are
  /// unknown (rotated away long ago) or the init is broken.
  static RatchetSession respond({
    required NostrKeyPair me,
    required String peer,
    required String sessionId,
    required RatchetInit init,
    required OwnPrekeys prekeys,
    int? nowSeconds,
  }) {
    final spk = prekeys.signedPrekeyById(init.signedPrekeyId);
    final pq = prekeys.pqPrekeyById(init.pqPrekeyId);
    if (spk == null || pq == null) throw ArgumentError('Unknown prekey');
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(sessionId)) throw ArgumentError('Bad session id');
    final dh1 = HahaCipher.sharedX(spk.privateKeyHex, peer);
    final dh2 = HahaCipher.sharedX(me.privateKeyHex, init.ephemeral);
    final dh3 = HahaCipher.sharedX(spk.privateKeyHex, init.ephemeral);
    final ss = MlKem768.decapsulate(pq.secretKey, init.kemCiphertext);
    final sk = _hkdf(_zeros, concatBytes(<List<int>>[_ff, dh1, dh2, dh3, ss]), _pqxdhInfo, 32);
    final now = nowSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return RatchetSession._(
      id: sessionId,
      peer: peer,
      initiator: false,
      ad: Uint8List.fromList(<int>[...Hex.decode(peer), ...Hex.decode(me.publicKeyHex)]),
      rk: sk,
      dhs: spk,
      dhr: null,
      cks: null,
      ckr: null,
      ns: 0,
      nr: 0,
      pn: 0,
      inbox: _hkdf(_zeros, sk, 'haha-inbox-v1', 32),
      init: null,
      confirmed: true,
      createdAt: now,
      lastUsedAt: now,
      skipped: <String, _Skipped>{},
    );
  }

  /// The receive key of one side of [session] for UTC day [day] (days since
  /// 1970-01-01): wraps to the initiator ([toInitiator]) or to the responder
  /// are addressed to this key's public key that day. Both phones compute
  /// the same key; nobody else can.
  static NostrKeyPair inboxKey(
    Uint8List inboxSecret, {
    required bool toInitiator,
    required int day,
  }) {
    var counter = 0;
    while (true) {
      final seed = _hkdf(
        _zeros,
        inboxSecret,
        'haha-inbox-v1 ${toInitiator ? 'initiator' : 'responder'} $day $counter',
        32,
      );
      final d = BigInt.parse(Hex.encode(seed), radix: 16);
      if (Secp256k1.isValidScalar(d)) {
        return NostrKeyPair.fromPrivateKey(Hex.encode(seed));
      }
      counter++;
    }
  }

  /// UTC day number of [seconds] (unix time).
  static int dayOf(int seconds) => seconds ~/ 86400;

  // --- KDFs -------------------------------------------------------------------

  static (Uint8List, Uint8List) _kdfRk(Uint8List rk, Uint8List dhOut) {
    final out = _hkdf(rk, dhOut, 'haha-dr-v1 root', 64);
    return (Uint8List.sublistView(out, 0, 32), Uint8List.sublistView(out, 32, 64));
  }

  static (Uint8List, Uint8List) _kdfCk(Uint8List ck) {
    final mk = Uint8List.fromList(Hmac(sha256, ck).convert(const <int>[1]).bytes);
    final next = Uint8List.fromList(Hmac(sha256, ck).convert(const <int>[2]).bytes);
    return (next, mk);
  }

  /// HKDF-SHA256 (RFC 5869).
  static Uint8List _hkdf(List<int> salt, List<int> ikm, String info, int length) {
    final prk = Hmac(sha256, salt.isEmpty ? _zeros : salt).convert(ikm).bytes;
    final out = BytesBuilder(copy: false);
    var t = <int>[];
    var i = 1;
    final infoBytes = utf8.encode(info);
    while (out.length < length) {
      t = Hmac(sha256, prk).convert(<int>[...t, ...infoBytes, i++]).bytes;
      out.add(t);
    }
    return Uint8List.fromList(out.toBytes().sublist(0, length));
  }
}

/// What the initiator adds to its messages until the responder has
/// answered: enough for the responder to run PQXDH.
class RatchetInit {
  const RatchetInit({
    required this.ephemeral,
    required this.kemCiphertext,
    required this.signedPrekeyId,
    required this.pqPrekeyId,
  });

  final String ephemeral;
  final Uint8List kemCiphertext;
  final String signedPrekeyId;
  final String pqPrekeyId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'ek': ephemeral,
    'ct': base64.encode(kemCiphertext),
    'spk': signedPrekeyId,
    'pq': pqPrekeyId,
  };

  static RatchetInit fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Bad ratchet init');
    final ek = json['ek'];
    final ct = json['ct'];
    final spk = json['spk'];
    final pq = json['pq'];
    if (ek is! String ||
        !isValidPublicKeyHex(ek) ||
        ct is! String ||
        spk is! String ||
        pq is! String) {
      throw const FormatException('Bad ratchet init');
    }
    final bytes = base64.decode(ct);
    if (bytes.length != MlKem768.ciphertextBytes) throw const FormatException('Bad ratchet init');
    return RatchetInit(ephemeral: ek, kemCiphertext: bytes, signedPrekeyId: spk, pqPrekeyId: pq);
  }
}

/// One encrypted Double Ratchet message: what goes inside the seal.
class RatchetMessage {
  const RatchetMessage({
    required this.sessionId,
    required this.dh,
    required this.pn,
    required this.n,
    required this.ciphertext,
    this.init,
  });

  final String sessionId;
  final String dh;
  final int pn;
  final int n;
  final Uint8List ciphertext;
  final RatchetInit? init;

  /// Associated data of the header (with the session's identity keys).
  List<int> get headerBytes => utf8.encode('haha-dr-v1|$sessionId|$dh|$pn|$n');

  String encode() => jsonEncode(<String, dynamic>{
    'dr': 1,
    'sid': sessionId,
    'h': <String, dynamic>{'dh': dh, 'pn': pn, 'n': n},
    'c': base64.encode(ciphertext),
    if (init != null) 'i': init!.toJson(),
  });

  /// Null when [text] is not a ratchet message at all; throws
  /// [FormatException] when it is one but broken.
  static RatchetMessage? tryDecode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return null;
    }
    if (json is! Map || json['dr'] != 1) return null;
    final sid = json['sid'];
    final h = json['h'];
    final c = json['c'];
    if (sid is! String || !RegExp(r'^[0-9a-f]{32}$').hasMatch(sid) || h is! Map || c is! String) {
      throw const FormatException('Bad ratchet message');
    }
    final dh = h['dh'];
    final pn = h['pn'];
    final n = h['n'];
    if (dh is! String || !isValidPublicKeyHex(dh) || pn is! int || n is! int || pn < 0 || n < 0) {
      throw const FormatException('Bad ratchet header');
    }
    return RatchetMessage(
      sessionId: sid,
      dh: dh,
      pn: pn,
      n: n,
      ciphertext: base64.decode(c),
      init: json['i'] == null ? null : RatchetInit.fromJson(json['i']),
    );
  }
}

class _Skipped {
  const _Skipped(this.key, this.at);
  final Uint8List key;
  final int at;
}

/// A Double Ratchet session with one contact. [encrypt] and [decrypt]
/// change the state; save it ([toJson]) after each call. [decrypt] leaves
/// the state untouched when it throws.
class RatchetSession {
  RatchetSession._({
    required this.id,
    required this.peer,
    required this.initiator,
    required this._ad,
    required this._rk,
    required this._dhs,
    required this._dhr,
    required this._cks,
    required this._ckr,
    required this._ns,
    required this._nr,
    required this._pn,
    required this.inbox,
    required this.init,
    required this.confirmed,
    required this.createdAt,
    required this.lastUsedAt,
    required this._skipped,
  });

  final String id;

  /// The contact's Nostr public key.
  final String peer;

  /// True on the phone that started the session (ran PQXDH as A).
  final bool initiator;

  /// Secret both phones derive their daily receive keys from.
  final Uint8List inbox;

  /// Sent with every message until [confirmed] (initiator only).
  RatchetInit? init;

  /// True once the contact answered in this session (always true for the
  /// responder): the init is no longer needed, and the contact knows the
  /// session's receive keys.
  bool confirmed;

  final int createdAt;
  int lastUsedAt;

  final Uint8List _ad;
  Uint8List _rk;
  NostrKeyPair _dhs;
  String? _dhr;
  Uint8List? _cks;
  Uint8List? _ckr;
  int _ns;
  int _nr;
  int _pn;
  final Map<String, _Skipped> _skipped;

  /// Our receive key for this contact on [day].
  NostrKeyPair myInboxKey(int day) => Ratchet.inboxKey(inbox, toInitiator: initiator, day: day);

  /// The contact's receive key for us on [day].
  NostrKeyPair peerInboxKey(int day) => Ratchet.inboxKey(inbox, toInitiator: !initiator, day: day);

  bool get canSend => _cks != null;

  /// True when [pubkeyHex] is one of the two identities of this session.
  bool involves(String pubkeyHex) {
    final ad = Hex.encode(_ad);
    return ad.substring(0, 64) == pubkeyHex || ad.substring(64) == pubkeyHex;
  }

  /// Encrypts [plaintext] as the next message of the sending chain.
  RatchetMessage encrypt(Uint8List plaintext, {int? nowSeconds}) {
    final cks = _cks;
    if (cks == null) throw StateError('This session cannot send yet');
    final (next, mk) = Ratchet._kdfCk(cks);
    _cks = next;
    final header = RatchetMessage(
      sessionId: id,
      dh: _dhs.publicKeyHex,
      pn: _pn,
      n: _ns,
      ciphertext: Uint8List(0),
      init: confirmed ? null : init,
    );
    _ns++;
    lastUsedAt = nowSeconds ?? lastUsedAt;
    final ct = HahaCipher.encryptBytes(plaintext, mk, aad: <int>[..._ad, ...header.headerBytes]);
    return RatchetMessage(
      sessionId: id,
      dh: header.dh,
      pn: header.pn,
      n: header.n,
      ciphertext: ct,
      init: header.init,
    );
  }

  /// Decrypts [m]. Throws [FormatException] (and keeps the state) when it
  /// does not open: a forged, changed, replayed or too far skipped message.
  Uint8List decrypt(RatchetMessage m, {int? nowSeconds}) {
    if (m.sessionId != id) throw const FormatException('Other session');
    final now = nowSeconds ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final aad = <int>[..._ad, ...m.headerBytes];
    final skippedKey = '${m.dh}:${m.n}';
    final old = _skipped[skippedKey];
    if (old != null) {
      final plain = _open(m.ciphertext, old.key, aad);
      _skipped.remove(skippedKey);
      _afterReceive(now);
      return plain;
    }
    // Work on a copy; commit only when the message opens.
    final copy = _clone();
    if (m.dh != copy._dhr) {
      copy._skip(m.pn, now);
      copy._dhRatchet(m.dh);
    }
    copy._skip(m.n, now);
    final (next, mk) = Ratchet._kdfCk(copy._ckr!);
    copy._ckr = next;
    copy._nr++;
    final plain = _open(m.ciphertext, mk, aad);
    _commit(copy);
    _afterReceive(now);
    return plain;
  }

  /// Forgets message keys kept for messages that never came, after
  /// [maxAgeSeconds] (the 72-hour receive window).
  void pruneSkipped(int nowSeconds, {int maxAgeSeconds = 72 * 3600 + 600}) {
    _skipped.removeWhere((_, s) => nowSeconds - s.at > maxAgeSeconds);
  }

  void _afterReceive(int now) {
    confirmed = true;
    init = null;
    lastUsedAt = now;
  }

  static Uint8List _open(Uint8List ct, Uint8List key, List<int> aad) {
    try {
      return HahaCipher.decryptBytes(ct, key, aad: aad);
    } on FormatException {
      throw const FormatException('Ratchet message does not open');
    }
  }

  void _skip(int until, int now) {
    final ckr = _ckr;
    if (ckr == null) return;
    if (until - _nr > Ratchet.maxSkip) throw const FormatException('Too many skipped messages');
    var ck = ckr;
    while (_nr < until) {
      final (next, mk) = Ratchet._kdfCk(ck);
      _skipped['${_dhr!}:$_nr'] = _Skipped(mk, now);
      ck = next;
      _nr++;
    }
    _ckr = ck;
    // Bound the memory a hostile contact could make us use.
    while (_skipped.length > Ratchet.maxSkip * 2) {
      _skipped.remove(_skipped.keys.first);
    }
  }

  void _dhRatchet(String theirDh) {
    _pn = _ns;
    _ns = 0;
    _nr = 0;
    _dhr = theirDh;
    final (rk1, ckr) = Ratchet._kdfRk(_rk, HahaCipher.sharedX(_dhs.privateKeyHex, theirDh));
    _rk = rk1;
    _ckr = ckr;
    _dhs = NostrKeyPair.generate();
    final (rk2, cks) = Ratchet._kdfRk(_rk, HahaCipher.sharedX(_dhs.privateKeyHex, theirDh));
    _rk = rk2;
    _cks = cks;
  }

  RatchetSession _clone() => RatchetSession.fromJson(toJson());

  void _commit(RatchetSession c) {
    _rk = c._rk;
    _dhs = c._dhs;
    _dhr = c._dhr;
    _cks = c._cks;
    _ckr = c._ckr;
    _ns = c._ns;
    _nr = c._nr;
    _pn = c._pn;
    _skipped
      ..clear()
      ..addAll(c._skipped);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'v': 1,
    'id': id,
    'peer': peer,
    'initiator': initiator,
    'ad': Hex.encode(_ad),
    'rk': Hex.encode(_rk),
    'dhs': _dhs.privateKeyHex,
    'dhr': _dhr,
    'cks': _cks == null ? null : Hex.encode(_cks!),
    'ckr': _ckr == null ? null : Hex.encode(_ckr!),
    'ns': _ns,
    'nr': _nr,
    'pn': _pn,
    'inbox': Hex.encode(inbox),
    'init': init?.toJson(),
    'confirmed': confirmed,
    'created': createdAt,
    'used': lastUsedAt,
    'skipped': <String, dynamic>{
      for (final e in _skipped.entries) e.key: <dynamic>[Hex.encode(e.value.key), e.value.at],
    },
  };

  static RatchetSession fromJson(Map<String, dynamic> j) {
    Uint8List? opt(Object? v) => v == null ? null : Hex.decode(v as String);
    final skipped = <String, _Skipped>{};
    final raw = (j['skipped'] as Map?) ?? const <String, dynamic>{};
    for (final e in raw.entries) {
      final v = e.value as List<dynamic>;
      skipped[e.key as String] = _Skipped(Hex.decode(v[0] as String), v[1] as int);
    }
    return RatchetSession._(
      id: j['id'] as String,
      peer: j['peer'] as String,
      initiator: j['initiator'] as bool,
      ad: Hex.decode(j['ad'] as String),
      rk: Hex.decode(j['rk'] as String),
      dhs: NostrKeyPair.fromPrivateKey(j['dhs'] as String),
      dhr: j['dhr'] as String?,
      cks: opt(j['cks']),
      ckr: opt(j['ckr']),
      ns: j['ns'] as int,
      nr: j['nr'] as int,
      pn: j['pn'] as int,
      inbox: Hex.decode(j['inbox'] as String),
      init: j['init'] == null ? null : RatchetInit.fromJson(j['init']),
      confirmed: j['confirmed'] as bool,
      createdAt: j['created'] as int,
      lastUsedAt: j['used'] as int,
      skipped: skipped,
    );
  }
}

/// A contact's published prekeys (from their kind [PrekeyBundle.kind] event).
class PrekeyBundle {
  const PrekeyBundle({
    required this.identity,
    required this.signedPrekey,
    required this.signedPrekeyId,
    required this.pqPrekey,
    required this.pqPrekeyId,
    required this.createdAt,
  });

  /// Replaceable Nostr event kind of a HaHa prekey bundle (not a public NIP).
  static const int kind = 10446;

  final String identity;
  final String signedPrekey;
  final String signedPrekeyId;
  final Uint8List pqPrekey;
  final String pqPrekeyId;
  final int createdAt;

  String encodeContent() => jsonEncode(<String, dynamic>{
    'v': 1,
    'spk': signedPrekey,
    'spk_id': signedPrekeyId,
    'pq': base64.encode(pqPrekey),
    'pq_id': pqPrekeyId,
  });

  /// From an event already checked to be signed by [identity] (the event's
  /// pubkey). Throws [FormatException] for anything broken.
  static PrekeyBundle fromContent(String identity, String content, int createdAt) {
    final Object? j;
    try {
      j = jsonDecode(content);
    } on FormatException {
      throw const FormatException('Bad prekey bundle');
    }
    if (j is! Map || j['v'] != 1) throw const FormatException('Bad prekey bundle');
    final spk = j['spk'];
    final spkId = j['spk_id'];
    final pq = j['pq'];
    final pqId = j['pq_id'];
    if (spk is! String ||
        !isValidPublicKeyHex(spk) ||
        spkId is! String ||
        pq is! String ||
        pqId is! String) {
      throw const FormatException('Bad prekey bundle');
    }
    final pqBytes = base64.decode(pq);
    if (pqBytes.length != MlKem768.publicKeyBytes) throw const FormatException('Bad prekey bundle');
    return PrekeyBundle(
      identity: identity,
      signedPrekey: spk,
      signedPrekeyId: spkId,
      pqPrekey: pqBytes,
      pqPrekeyId: pqId,
      createdAt: createdAt,
    );
  }
}

/// Our own prekeys: the current ones (published) and the ones replaced in
/// the last [keepOldSeconds], still accepted for late session inits.
class OwnPrekeys {
  OwnPrekeys._(this._spks, this._pqs);

  /// A new signed prekey and ML-KEM prekey every day.
  static const int rotateAfterSeconds = 24 * 3600;

  /// Replaced prekeys are kept 4 more days: a contact may use a bundle it
  /// fetched up to 12 hours earlier, and its first message may take the
  /// whole 72-hour receive window to arrive. After that they are deleted,
  /// so a stolen phone cannot open older session inits.
  static const int keepOldSeconds = 4 * 24 * 3600;

  final List<(String, NostrKeyPair, int)> _spks;
  final List<(String, MlKemKeyPair, int)> _pqs;

  static OwnPrekeys fresh(int nowSeconds) {
    final p = OwnPrekeys._(<(String, NostrKeyPair, int)>[], <(String, MlKemKeyPair, int)>[]);
    p._addNew(nowSeconds);
    return p;
  }

  void _addNew(int now) {
    _spks.add((Hex.encode(Schnorr.randomBytes(8)), NostrKeyPair.generate(), now));
    _pqs.add((Hex.encode(Schnorr.randomBytes(8)), MlKem768.generate(), now));
  }

  /// Rotates when the current prekeys are a week old and drops expired old
  /// ones. True when the published bundle must change.
  bool rotateIfDue(int now) {
    var changed = false;
    if (now - _spks.last.$3 >= rotateAfterSeconds) {
      _addNew(now);
      changed = true;
    }
    // Keep the current one always; old ones until keepOldSeconds after
    // they were replaced (their successor's creation time).
    for (var i = _spks.length - 2; i >= 0; i--) {
      if (now - _spks[i + 1].$3 > keepOldSeconds) _spks.removeAt(i);
    }
    for (var i = _pqs.length - 2; i >= 0; i--) {
      if (now - _pqs[i + 1].$3 > keepOldSeconds) _pqs.removeAt(i);
    }
    return changed;
  }

  PrekeyBundle bundle(String identity) => PrekeyBundle(
    identity: identity,
    signedPrekey: _spks.last.$2.publicKeyHex,
    signedPrekeyId: _spks.last.$1,
    pqPrekey: _pqs.last.$2.publicKey,
    pqPrekeyId: _pqs.last.$1,
    createdAt: _spks.last.$3,
  );

  NostrKeyPair? signedPrekeyById(String id) {
    for (final s in _spks) {
      if (s.$1 == id) return s.$2;
    }
    return null;
  }

  MlKemKeyPair? pqPrekeyById(String id) {
    for (final p in _pqs) {
      if (p.$1 == id) return p.$2;
    }
    return null;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'v': 1,
    'spk': <dynamic>[
      for (final s in _spks) <dynamic>[s.$1, s.$2.privateKeyHex, s.$3],
    ],
    'pq': <dynamic>[
      for (final p in _pqs)
        <dynamic>[p.$1, base64.encode(p.$2.publicKey), base64.encode(p.$2.secretKey), p.$3],
    ],
  };

  static OwnPrekeys fromJson(Map<String, dynamic> j) => OwnPrekeys._(
    <(String, NostrKeyPair, int)>[
      for (final s in j['spk'] as List<dynamic>)
        (s[0] as String, NostrKeyPair.fromPrivateKey(s[1] as String), s[2] as int),
    ],
    <(String, MlKemKeyPair, int)>[
      for (final p in j['pq'] as List<dynamic>)
        (
          p[0] as String,
          MlKemKeyPair(
            publicKey: base64.decode(p[1] as String),
            secretKey: base64.decode(p[2] as String),
          ),
          p[3] as int,
        ),
    ],
  );
}
