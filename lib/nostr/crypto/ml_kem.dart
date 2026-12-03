import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/digests/sha3.dart';
import 'package:pointycastle/digests/shake.dart';

/// ML-KEM-768 (FIPS 203, August 2024), the post-quantum key encapsulation
/// of HaHa's PQXDH (28/11/2026). Pure Dart, so the same code runs in the app
/// and in the tests; checked against BouncyCastle 1.79's ML-KEM-768 with
/// vectors generated on the developer's PC (HaHa Tests,
/// `security/ml_kem_test.dart`).
///
/// Sizes: encapsulation key 1,184 bytes, decapsulation key 2,400 bytes,
/// ciphertext 1,088 bytes, shared secret 32 bytes.
///
/// Not constant-time (Dart has no such guarantees): fine for keys that live
/// on the phone and are never exposed to a remote timing oracle, as HaHa's
/// are (decapsulation only runs on messages already authenticated by the
/// Nostr signature of the seal).
class MlKem768 {
  MlKem768._();

  static const int publicKeyBytes = 1184;
  static const int secretKeyBytes = 2400;
  static const int ciphertextBytes = 1088;
  static const int sharedSecretBytes = 32;

  static const int _n = 256;
  static const int _q = 3329;
  static const int _k = 3;
  static const int _eta1 = 2;
  static const int _eta2 = 2;
  static const int _du = 10;
  static const int _dv = 4;

  static final Random _random = Random.secure();

  /// A new key pair. [d] and [z] (32 bytes each) are only for test vectors.
  static MlKemKeyPair generate({Uint8List? d, Uint8List? z}) {
    final dd = d ?? _randomBytes(32);
    final zz = z ?? _randomBytes(32);
    if (dd.length != 32 || zz.length != 32) throw ArgumentError('d and z must be 32 bytes');
    final (ek, dkPke) = _pkeKeyGen(dd);
    final dk = Uint8List(secretKeyBytes)
      ..setRange(0, 1152, dkPke)
      ..setRange(1152, 2336, ek)
      ..setRange(2336, 2368, _h(ek))
      ..setRange(2368, 2400, zz);
    return MlKemKeyPair(publicKey: ek, secretKey: dk);
  }

  /// Encapsulates a fresh shared secret to [publicKey]. [m] (32 bytes) is
  /// only for test vectors. Throws [ArgumentError] for a malformed key
  /// (FIPS 203 input checks).
  static MlKemEncapsulation encapsulate(Uint8List publicKey, {Uint8List? m}) {
    _checkPublicKey(publicKey);
    final mm = m ?? _randomBytes(32);
    if (mm.length != 32) throw ArgumentError('m must be 32 bytes');
    final kr = _g(<int>[...mm, ..._h(publicKey)]);
    final key = Uint8List.sublistView(kr, 0, 32);
    final r = Uint8List.sublistView(kr, 32, 64);
    final c = _pkeEncrypt(publicKey, mm, r);
    return MlKemEncapsulation(ciphertext: c, sharedSecret: Uint8List.fromList(key));
  }

  /// The shared secret in [ciphertext] for [secretKey]. A changed
  /// ciphertext gives a different, pseudo-random secret (implicit
  /// rejection), never an error.
  static Uint8List decapsulate(Uint8List secretKey, Uint8List ciphertext) {
    if (secretKey.length != secretKeyBytes) throw ArgumentError('Invalid ML-KEM-768 secret key');
    if (ciphertext.length != ciphertextBytes) throw ArgumentError('Invalid ML-KEM-768 ciphertext');
    final dkPke = Uint8List.sublistView(secretKey, 0, 1152);
    final ek = Uint8List.sublistView(secretKey, 1152, 2336);
    final h = Uint8List.sublistView(secretKey, 2336, 2368);
    final z = Uint8List.sublistView(secretKey, 2368, 2400);
    // FIPS 203 hash check of the secret key.
    if (!_equal(_h(ek), h)) throw ArgumentError('Invalid ML-KEM-768 secret key');
    final m = _pkeDecrypt(dkPke, ciphertext);
    final kr = _g(<int>[...m, ...h]);
    final key = Uint8List.sublistView(kr, 0, 32);
    final r = Uint8List.sublistView(kr, 32, 64);
    final kBar = _j(<int>[...z, ...ciphertext]);
    final c2 = _pkeEncrypt(ek, m, r);
    return Uint8List.fromList(_equal(c2, ciphertext) ? key : kBar);
  }

  // --- K-PKE ------------------------------------------------------------

  static (Uint8List, Uint8List) _pkeKeyGen(Uint8List d) {
    final rs = _g(<int>[...d, _k]);
    final rho = Uint8List.sublistView(rs, 0, 32);
    final sigma = Uint8List.sublistView(rs, 32, 64);
    final a = _matrix(rho);
    var n = 0;
    final s = <List<int>>[];
    for (var i = 0; i < _k; i++) {
      s.add(_ntt(_cbd(_prf(sigma, n++, _eta1), _eta1)));
    }
    final e = <List<int>>[];
    for (var i = 0; i < _k; i++) {
      e.add(_ntt(_cbd(_prf(sigma, n++, _eta1), _eta1)));
    }
    final ek = BytesBuilder(copy: false);
    final dk = BytesBuilder(copy: false);
    for (var i = 0; i < _k; i++) {
      var t = List<int>.filled(_n, 0);
      for (var j = 0; j < _k; j++) {
        t = _add(t, _mulNtt(a[i][j], s[j]));
      }
      t = _add(t, e[i]);
      ek.add(_encode(t, 12));
      dk.add(_encode(s[i], 12));
    }
    ek.add(rho);
    return (ek.toBytes(), dk.toBytes());
  }

  static Uint8List _pkeEncrypt(Uint8List ek, List<int> m, List<int> r) {
    final t = <List<int>>[
      for (var i = 0; i < _k; i++) _decode(Uint8List.sublistView(ek, 384 * i, 384 * (i + 1)), 12),
    ];
    final rho = Uint8List.sublistView(ek, 1152, 1184);
    final a = _matrix(rho);
    var n = 0;
    final y = <List<int>>[];
    for (var i = 0; i < _k; i++) {
      y.add(_ntt(_cbd(_prf(r, n++, _eta1), _eta1)));
    }
    final e1 = <List<int>>[];
    for (var i = 0; i < _k; i++) {
      e1.add(_cbd(_prf(r, n++, _eta2), _eta2));
    }
    final e2 = _cbd(_prf(r, n++, _eta2), _eta2);
    final out = BytesBuilder(copy: false);
    for (var i = 0; i < _k; i++) {
      var acc = List<int>.filled(_n, 0);
      for (var j = 0; j < _k; j++) {
        acc = _add(acc, _mulNtt(a[j][i], y[j]));
      }
      final u = _add(_invNtt(acc), e1[i]);
      out.add(_encode(u.map((c) => _compress(c, _du)).toList(), _du));
    }
    var acc = List<int>.filled(_n, 0);
    for (var j = 0; j < _k; j++) {
      acc = _add(acc, _mulNtt(t[j], y[j]));
    }
    final mu = _decode(Uint8List.fromList(m), 1).map((b) => _decompress(b, 1)).toList();
    final v = _add(_add(_invNtt(acc), e2), mu);
    out.add(_encode(v.map((c) => _compress(c, _dv)).toList(), _dv));
    return out.toBytes();
  }

  static Uint8List _pkeDecrypt(Uint8List dk, Uint8List c) {
    final uBytes = 32 * _du;
    final u = <List<int>>[
      for (var i = 0; i < _k; i++)
        _decode(
          Uint8List.sublistView(c, uBytes * i, uBytes * (i + 1)),
          _du,
        ).map((x) => _decompress(x, _du)).toList(),
    ];
    final v = _decode(
      Uint8List.sublistView(c, uBytes * _k),
      _dv,
    ).map((x) => _decompress(x, _dv)).toList();
    var acc = List<int>.filled(_n, 0);
    for (var i = 0; i < _k; i++) {
      final s = _decode(Uint8List.sublistView(dk, 384 * i, 384 * (i + 1)), 12);
      acc = _add(acc, _mulNtt(s, _ntt(u[i])));
    }
    final w = _sub(v, _invNtt(acc));
    return _encode(w.map((x) => _compress(x, 1)).toList(), 1);
  }

  // --- sampling -----------------------------------------------------------

  /// A_hat[i][j] = SampleNTT(rho || j || i).
  static List<List<List<int>>> _matrix(Uint8List rho) => <List<List<int>>>[
    for (var i = 0; i < _k; i++) <List<int>>[for (var j = 0; j < _k; j++) _sampleNtt(rho, j, i)],
  ];

  static List<int> _sampleNtt(Uint8List rho, int j, int i) {
    final xof = SHAKEDigest(128);
    final seed = Uint8List.fromList(<int>[...rho, j, i]);
    xof.update(seed, 0, seed.length);
    final out = List<int>.filled(_n, 0);
    final buf = Uint8List(168);
    var count = 0;
    while (count < _n) {
      xof.doOutput(buf, 0, buf.length);
      for (var p = 0; p + 3 <= buf.length && count < _n; p += 3) {
        final d1 = buf[p] + 256 * (buf[p + 1] & 0x0f);
        final d2 = (buf[p + 1] >> 4) + 16 * buf[p + 2];
        if (d1 < _q) out[count++] = d1;
        if (d2 < _q && count < _n) out[count++] = d2;
      }
    }
    return out;
  }

  static Uint8List _prf(List<int> s, int b, int eta) {
    final xof = SHAKEDigest(256);
    final input = Uint8List.fromList(<int>[...s, b]);
    xof.update(input, 0, input.length);
    final out = Uint8List(64 * eta);
    xof.doFinalRange(out, 0, out.length);
    return out;
  }

  static List<int> _cbd(Uint8List bytes, int eta) {
    final f = List<int>.filled(_n, 0);
    int bit(int i) => (bytes[i >> 3] >> (i & 7)) & 1;
    for (var i = 0; i < _n; i++) {
      var x = 0;
      var y = 0;
      for (var j = 0; j < eta; j++) {
        x += bit(2 * i * eta + j);
        y += bit(2 * i * eta + eta + j);
      }
      f[i] = (x - y) % _q;
    }
    return f;
  }

  // --- NTT ------------------------------------------------------------------

  static final List<int> _zetas = () {
    int bitRev7(int x) {
      var r = 0;
      for (var i = 0; i < 7; i++) {
        r |= ((x >> i) & 1) << (6 - i);
      }
      return r;
    }

    int pow(int b, int e) {
      var r = 1;
      for (var i = 0; i < e; i++) {
        r = r * b % _q;
      }
      return r;
    }

    return <int>[for (var i = 0; i < 128; i++) pow(17, bitRev7(i))];
  }();

  static final List<int> _gammas = () {
    int bitRev7(int x) {
      var r = 0;
      for (var i = 0; i < 7; i++) {
        r |= ((x >> i) & 1) << (6 - i);
      }
      return r;
    }

    int pow(int b, int e) {
      var r = 1;
      for (var i = 0; i < e; i++) {
        r = r * b % _q;
      }
      return r;
    }

    return <int>[for (var i = 0; i < 128; i++) pow(17, 2 * bitRev7(i) + 1)];
  }();

  static List<int> _ntt(List<int> input) {
    final f = List<int>.of(input);
    var i = 1;
    for (var len = 128; len >= 2; len >>= 1) {
      for (var start = 0; start < 256; start += 2 * len) {
        final zeta = _zetas[i++];
        for (var j = start; j < start + len; j++) {
          final t = zeta * f[j + len] % _q;
          f[j + len] = (f[j] - t) % _q;
          f[j] = (f[j] + t) % _q;
        }
      }
    }
    return f;
  }

  static List<int> _invNtt(List<int> input) {
    final f = List<int>.of(input);
    var i = 127;
    for (var len = 2; len <= 128; len <<= 1) {
      for (var start = 0; start < 256; start += 2 * len) {
        final zeta = _zetas[i--];
        for (var j = start; j < start + len; j++) {
          final t = f[j];
          f[j] = (t + f[j + len]) % _q;
          f[j + len] = zeta * (f[j + len] - t) % _q;
        }
      }
    }
    for (var j = 0; j < 256; j++) {
      f[j] = f[j] * 3303 % _q;
    }
    return f;
  }

  static List<int> _mulNtt(List<int> f, List<int> g) {
    final h = List<int>.filled(_n, 0);
    for (var i = 0; i < 128; i++) {
      final a0 = f[2 * i], a1 = f[2 * i + 1], b0 = g[2 * i], b1 = g[2 * i + 1];
      final gamma = _gammas[i];
      h[2 * i] = (a0 * b0 + a1 * b1 % _q * gamma) % _q;
      h[2 * i + 1] = (a0 * b1 + a1 * b0) % _q;
    }
    return h;
  }

  static List<int> _add(List<int> a, List<int> b) => <int>[
    for (var i = 0; i < _n; i++) (a[i] + b[i]) % _q,
  ];

  static List<int> _sub(List<int> a, List<int> b) => <int>[
    for (var i = 0; i < _n; i++) (a[i] - b[i]) % _q,
  ];

  // --- encoding and compression ----------------------------------------------

  static int _compress(int x, int d) {
    // round((2^d / q) * x) mod 2^d, with x in [0, q).
    final v = ((x % _q) << d) + (_q >> 1);
    return (v ~/ _q) & ((1 << d) - 1);
  }

  static int _decompress(int y, int d) => (y * _q + (1 << (d - 1))) >> d;

  static Uint8List _encode(List<int> f, int d) {
    final out = Uint8List(32 * d);
    var bitPos = 0;
    for (var i = 0; i < _n; i++) {
      final a = d == 12 ? f[i] % _q : f[i];
      for (var b = 0; b < d; b++) {
        if ((a >> b) & 1 == 1) out[bitPos >> 3] |= 1 << (bitPos & 7);
        bitPos++;
      }
    }
    return out;
  }

  static List<int> _decode(Uint8List bytes, int d) {
    final f = List<int>.filled(_n, 0);
    var bitPos = 0;
    for (var i = 0; i < _n; i++) {
      var a = 0;
      for (var b = 0; b < d; b++) {
        a |= ((bytes[bitPos >> 3] >> (bitPos & 7)) & 1) << b;
        bitPos++;
      }
      f[i] = d == 12 ? a % _q : a;
    }
    return f;
  }

  /// FIPS 203 encapsulation key check: right length, and every coefficient
  /// already reduced modulo q.
  static void _checkPublicKey(Uint8List ek) {
    if (ek.length != publicKeyBytes) throw ArgumentError('Invalid ML-KEM-768 public key');
    for (var i = 0; i < _k; i++) {
      final slice = Uint8List.sublistView(ek, 384 * i, 384 * (i + 1));
      var bitPos = 0;
      for (var c = 0; c < _n; c++) {
        var a = 0;
        for (var b = 0; b < 12; b++) {
          a |= ((slice[bitPos >> 3] >> (bitPos & 7)) & 1) << b;
          bitPos++;
        }
        if (a >= _q) throw ArgumentError('Invalid ML-KEM-768 public key');
      }
    }
  }

  // --- hashes -----------------------------------------------------------------

  static Uint8List _h(List<int> data) => _sha3(256, data);

  static Uint8List _g(List<int> data) => _sha3(512, data);

  static Uint8List _j(List<int> data) {
    final xof = SHAKEDigest(256);
    final input = Uint8List.fromList(data);
    xof.update(input, 0, input.length);
    final out = Uint8List(32);
    xof.doFinalRange(out, 0, 32);
    return out;
  }

  static Uint8List _sha3(int bits, List<int> data) {
    final d = SHA3Digest(bits);
    final input = Uint8List.fromList(data);
    d.update(input, 0, input.length);
    final out = Uint8List(bits ~/ 8);
    d.doFinal(out, 0);
    return out;
  }

  static Uint8List _randomBytes(int n) =>
      Uint8List.fromList(List<int>.generate(n, (_) => _random.nextInt(256)));

  static bool _equal(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

class MlKemKeyPair {
  const MlKemKeyPair({required this.publicKey, required this.secretKey});

  /// Encapsulation key (1,184 bytes): can be published.
  final Uint8List publicKey;

  /// Decapsulation key (2,400 bytes): never leaves the phone.
  final Uint8List secretKey;
}

class MlKemEncapsulation {
  const MlKemEncapsulation({required this.ciphertext, required this.sharedSecret});

  final Uint8List ciphertext;
  final Uint8List sharedSecret;
}
