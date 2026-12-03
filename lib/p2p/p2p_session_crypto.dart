import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';

import '../nostr/crypto/hex.dart';
import '../nostr/crypto/nip44.dart';
import '../nostr/keys.dart';

/// Module 7: mã hoá đầu cuối của một lần nối thẳng, chống tấn công xen giữa
/// (man-in-the-middle).
///
/// Ba lớp bảo vệ chồng lên nhau:
///
/// 1. Tín hiệu dựng kết nối (offer/answer, kèm vân tay DTLS của WebRTC) đi
///    trong gift wrap NIP-59: ký bằng khoá Nostr của người gửi và mã hoá
///    NIP-44 cho đúng người nhận. Relay hay kẻ nghe lén không đọc, không
///    sửa, không giả được tín hiệu; nên cũng không chèn được vân tay DTLS của
///    mình vào giữa.
/// 2. Mỗi phiên, mỗi máy sinh một khoá tạm secp256k1 (gửi trong tín hiệu đã
///    ký). Khoá phiên ([P2pSessionKeys.derive]) =
///    HKDF-SHA256(
///      IKM  = ECDH(khoá tạm của mình, khoá tạm của máy kia)
///             ‖ ECDH(khoá Nostr của mình, khoá Nostr của máy kia),
///      muối = SHA-256("haha-p2p-v1" ‖ mã lần truyền ‖ mã phiên),
///      info = "haha-p2p-v1" ‖ hai khoá tạm ‖ SHA-256(SDP offer)
///             ‖ SHA-256(SDP answer), 64 byte)
///    Hai máy gửi nhau mã xác nhận HMAC ([helloMac]) trước mọi dữ liệu:
///    chỉ đúng hai máy có hai khoá riêng tư mới ra cùng khoá phiên; ai đứng
///    giữa (kể cả khi bằng cách nào đó phá được DTLS) bị phát hiện ngay và
///    kết nối bị cắt. Khoá tạm bị bỏ sau phiên: lộ khoá Nostr về sau cũng
///    không giải mã lại được phiên cũ (forward secrecy).
/// 3. File được mã hoá trên máy gửi bằng một khoá ngẫu nhiên mới (32 byte,
///    AES-256-GCM theo từng đoạn 1 MiB, `HahaFileFormat`). Khoá này chỉ đi
///    qua kết nối thẳng, bọc AES-256-GCM bằng khoá phiên ([sealFileKey]),
///    không bao giờ qua relay. Máy nhận kiểm tra SHA-256 của cả khối với mã
///    băm trong tin nhắn kind 15 đã ký.
class P2pSessionKeys {
  P2pSessionKeys._(this._mac, this._enc);

  static const String label = 'haha-p2p-v1';
  static const int macLength = 32;
  static const int _nonceLength = 12;
  static const int _tagLength = 16;
  static const int fileKeyLength = 32;

  /// Độ dài gói khoá file đã bọc: nonce + khoá + nhãn GCM.
  static const int sealedFileKeyLength = _nonceLength + fileKeyLength + _tagLength;

  final Uint8List _mac;
  final Uint8List _enc;

  /// Tính khoá phiên. Hai máy gọi với vai ngược nhau ([offerer]) và ra cùng
  /// một khoá. [offerSdp]/[answerSdp] là đúng chuỗi SDP đã gửi/nhận trong
  /// tín hiệu. Ném [ArgumentError] khi một khoá không hợp lệ.
  static P2pSessionKeys derive({
    required NostrKeyPair me,
    required String peerPubkey,
    required NostrKeyPair myEphemeral,
    required String peerEphemeralPubkey,
    required bool offerer,
    required String transferId,
    required String sessionId,
    required String offerSdp,
    required String answerSdp,
  }) {
    final ephemeral = Nip44.conversationKey(myEphemeral.privateKeyHex, peerEphemeralPubkey);
    final static_ = Nip44.conversationKey(me.privateKeyHex, peerPubkey);
    final offerKey = offerer ? myEphemeral.publicKeyHex : peerEphemeralPubkey;
    final answerKey = offerer ? peerEphemeralPubkey : myEphemeral.publicKeyHex;
    final salt = sha256.convert(<int>[
      ...utf8.encode(label),
      ...Hex.decode(transferId),
      ...Hex.decode(sessionId),
    ]).bytes;
    final info = <int>[
      ...utf8.encode(label),
      ...Hex.decode(offerKey),
      ...Hex.decode(answerKey),
      ...sha256.convert(utf8.encode(offerSdp)).bytes,
      ...sha256.convert(utf8.encode(answerSdp)).bytes,
    ];
    final okm = _hkdf(Uint8List.fromList(<int>[...ephemeral, ...static_]), salt, info, 64);
    return P2pSessionKeys._(
      Uint8List.fromList(okm.sublist(0, 32)),
      Uint8List.fromList(okm.sublist(32, 64)),
    );
  }

  /// HKDF-SHA256 (RFC 5869).
  static List<int> _hkdf(Uint8List ikm, List<int> salt, List<int> info, int length) {
    final prk = Hmac(sha256, salt).convert(ikm).bytes;
    final out = <int>[];
    var previous = <int>[];
    for (var i = 1; out.length < length; i++) {
      previous = Hmac(sha256, prk).convert(<int>[...previous, ...info, i]).bytes;
      out.addAll(previous);
    }
    return out.sublist(0, length);
  }

  /// Mã xác nhận của một vai: máy gửi file ("offerer") hay máy nhận.
  Uint8List helloMac({required bool offerer}) => Uint8List.fromList(
    Hmac(sha256, _mac).convert(utf8.encode('$label hello ${offerer ? 'offerer' : 'answerer'}')).bytes,
  );

  /// So mã xác nhận [mac] của máy kia (so trong thời gian không đổi).
  bool checkHello(Uint8List mac, {required bool fromOfferer}) {
    final expected = helloMac(offerer: fromOfferer);
    if (mac.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < mac.length; i++) {
      diff |= mac[i] ^ expected[i];
    }
    return diff == 0;
  }

  /// Bọc khoá file [fileKey] (32 byte) bằng khoá phiên: nonce ‖ bản mã ‖ nhãn.
  Uint8List sealFileKey(Uint8List fileKey, String transferId, {Random? random}) {
    if (fileKey.length != fileKeyLength) throw ArgumentError('File key must be 32 bytes');
    final rng = random ?? Random.secure();
    final nonce = Uint8List.fromList(List<int>.generate(_nonceLength, (_) => rng.nextInt(256)));
    final gcm = _gcm(true, nonce, transferId);
    final sealed = gcm.process(fileKey);
    return Uint8List.fromList(<int>[...nonce, ...sealed]);
  }

  /// Mở gói khoá file. Ném [FormatException] khi gói bị sửa hoặc sai khoá.
  Uint8List openFileKey(Uint8List sealed, String transferId) {
    if (sealed.length != sealedFileKeyLength) throw const FormatException('Bad sealed key');
    final nonce = Uint8List.sublistView(sealed, 0, _nonceLength);
    final gcm = _gcm(false, nonce, transferId);
    try {
      return gcm.process(Uint8List.sublistView(sealed, _nonceLength));
    } on InvalidCipherTextException {
      throw const FormatException('Sealed key does not authenticate');
    } on ArgumentError {
      throw const FormatException('Sealed key does not authenticate');
    }
  }

  GCMBlockCipher _gcm(bool encrypt, Uint8List nonce, String transferId) {
    final aad = Uint8List.fromList(<int>[...utf8.encode('$label key'), ...Hex.decode(transferId)]);
    return GCMBlockCipher(AESEngine())
      ..init(encrypt, AEADParameters(KeyParameter(_enc), _tagLength * 8, nonce, aad));
  }
}
