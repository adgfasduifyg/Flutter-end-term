import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'peer_link.dart';

/// Module 7: kết nối thẳng bằng WebRTC (thư viện flutter_webrtc, chạy
/// libwebrtc của Google trên Android). Chỉ có MỘT kênh dữ liệu (data
/// channel: SCTP trên DTLS, tin cậy, đúng thứ tự), không có âm thanh hay
/// hình ảnh, nên không cần quyền micro hay camera.
///
/// * Máy chủ STUN ([stunServers]) chỉ giúp mỗi máy biết địa chỉ công cộng
///   của mình; dữ liệu không đi qua chúng. KHÔNG dùng máy chủ TURN (TURN là
///   trung gian chuyển tiếp dữ liệu): hai máy không nối thẳng được thì
///   Haha thử lại sau, không đi đường vòng.
/// * Không "trickle ICE": chờ thu thập địa chỉ (tối đa [gatherTimeout]) rồi
///   mới gửi SDP, để mỗi chiều chỉ cần một tín hiệu qua relay.
/// * Vân tay DTLS nằm trong SDP; SDP đi trong tín hiệu đã ký và mã hoá
///   (gift wrap), nên không ai chèn được vào giữa kết nối DTLS.
class WebRtcPeerLinkFactory implements PeerLinkFactory {
  const WebRtcPeerLinkFactory({this.stunServers = defaultStunServers});

  /// Public STUN servers of several providers (26/11/2026: more of them,
  /// one on port 443 for networks that block other UDP ports). STUN only
  /// answers "your public address is ...": no data goes through it and it
  /// keeps nothing. Never TURN (user rule: true direct P2P only).
  static const List<String> defaultStunServers = <String>[
    'stun:stun.l.google.com:19302',
    'stun:stun1.l.google.com:19302',
    'stun:stun2.l.google.com:19302',
    'stun:stun.cloudflare.com:3478',
    'stun:global.stun.twilio.com:3478',
    'stun:stun.nextcloud.com:443',
  ];

  final List<String> stunServers;

  @override
  Future<PeerLink> create({required bool offerer}) async {
    final pc = await createPeerConnection(<String, dynamic>{
      'iceServers': <Map<String, dynamic>>[
        <String, dynamic>{'urls': stunServers},
      ],
      'sdpSemantics': 'unified-plan',
      'bundlePolicy': 'max-bundle',
      'rtcpMuxPolicy': 'require',
      // Direct paths only, but every kind: IPv6 and IPv4 host addresses
      // (same Wi-Fi, or IPv6 that most mobile networks route end to end),
      // addresses seen by STUN, and TCP candidates for networks that drop
      // UDP. Candidates are gathered before the call to save time.
      'iceTransportPolicy': 'all',
      'tcpCandidatePolicy': 'enabled',
      'candidateNetworkPolicy': 'all',
      'iceCandidatePoolSize': 2,
    });
    return WebRtcPeerLink._(pc, offerer: offerer);
  }
}

class WebRtcPeerLink implements PeerLink {
  WebRtcPeerLink._(this._pc, {required this.offerer}) {
    _pc.onIceGatheringState = (state) {
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete) _gathered();
    };
    _pc.onConnectionState = _onConnectionState;
    if (!offerer) _pc.onDataChannel = _attach;
  }

  /// Chờ thu thập địa chỉ ICE tối đa chừng này rồi gửi những gì đã có.
  static const Duration gatherTimeout = Duration(seconds: 6);

  /// Bộ đệm gửi vượt mức này thì chờ cho tới khi xuống dưới [_lowWater].
  static const int _highWater = 1024 * 1024;
  static const int _lowWater = 256 * 1024;

  final RTCPeerConnection _pc;
  final bool offerer;
  RTCDataChannel? _channel;

  final StreamController<Uint8List> _messages = StreamController<Uint8List>();
  final Completer<void> _open = Completer<void>();
  final Completer<void> _closed = Completer<void>();
  Completer<void>? _gathering;
  Timer? _disconnectTimer;
  int _sendsSinceCheck = 0;
  bool _closing = false;

  @override
  Stream<Uint8List> get messages => _messages.stream;

  @override
  Future<void> get closed => _closed.future;

  void _gathered() {
    final gathering = _gathering;
    if (gathering != null && !gathering.isCompleted) gathering.complete();
  }

  /// setLocalDescription rồi chờ thu thập địa chỉ; trả về SDP đầy đủ.
  Future<String> _localSdp(RTCSessionDescription description) async {
    _gathering = Completer<void>();
    await _pc.setLocalDescription(description);
    if (_pc.iceGatheringState == RTCIceGatheringState.RTCIceGatheringStateComplete) _gathered();
    try {
      await _gathering!.future.timeout(gatherTimeout);
    } on TimeoutException {
      // Gửi những địa chỉ đã có.
    }
    final local = await _pc.getLocalDescription();
    final sdp = local?.sdp;
    if (sdp == null || sdp.isEmpty) throw const PeerLinkException(PeerLinkFailure.failed, 'No SDP');
    return sdp;
  }

  @override
  Future<String> createOffer() async {
    try {
      final init = RTCDataChannelInit()
        ..ordered = true
        ..binaryType = 'binary';
      _attach(await _pc.createDataChannel('haha-file', init));
      return await _localSdp(await _pc.createOffer(<String, dynamic>{}));
    } on PeerLinkException {
      rethrow;
    } catch (e) {
      throw PeerLinkException(PeerLinkFailure.failed, '$e');
    }
  }

  @override
  Future<String> acceptOffer(String offerSdp) async {
    try {
      await _pc.setRemoteDescription(RTCSessionDescription(offerSdp, 'offer'));
      return await _localSdp(await _pc.createAnswer(<String, dynamic>{}));
    } on PeerLinkException {
      rethrow;
    } catch (e) {
      throw PeerLinkException(PeerLinkFailure.failed, '$e');
    }
  }

  @override
  Future<void> acceptAnswer(String answerSdp) async {
    try {
      await _pc.setRemoteDescription(RTCSessionDescription(answerSdp, 'answer'));
    } catch (e) {
      throw PeerLinkException(PeerLinkFailure.failed, '$e');
    }
  }

  void _attach(RTCDataChannel channel) {
    _channel = channel;
    channel.bufferedAmountLowThreshold = _lowWater;
    channel.onMessage = (message) {
      if (message.isBinary && !_messages.isClosed) _messages.add(message.binary);
    };
    channel.onDataChannelState = (state) {
      if (state == RTCDataChannelState.RTCDataChannelOpen) {
        if (!_open.isCompleted) _open.complete();
      } else if (state == RTCDataChannelState.RTCDataChannelClosed) {
        unawaited(close());
      }
    };
    if (channel.state == RTCDataChannelState.RTCDataChannelOpen && !_open.isCompleted) {
      _open.complete();
    }
  }

  void _onConnectionState(RTCPeerConnectionState state) {
    switch (state) {
      case RTCPeerConnectionState.RTCPeerConnectionStateFailed:
        _fail(const PeerLinkException(PeerLinkFailure.noRoute, 'ICE failed'));
      case RTCPeerConnectionState.RTCPeerConnectionStateClosed:
        _fail(const PeerLinkException(PeerLinkFailure.closed));
      case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected:
        // Mất mạng ngắn (đổi Wi-Fi): chờ một chút trước khi bỏ.
        _disconnectTimer ??= Timer(const Duration(seconds: 10), () {
          _fail(const PeerLinkException(PeerLinkFailure.closed, 'Disconnected'));
        });
      case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
        _disconnectTimer?.cancel();
        _disconnectTimer = null;
      case RTCPeerConnectionState.RTCPeerConnectionStateNew:
      case RTCPeerConnectionState.RTCPeerConnectionStateConnecting:
        break;
    }
  }

  void _fail(PeerLinkException error) {
    if (!_open.isCompleted) {
      _open.completeError(error);
      // Không ai chờ thì lỗi này không được báo là "chưa xử lý".
      _open.future.ignore();
    }
    unawaited(close());
  }

  @override
  Future<void> waitOpen(Duration timeout) async {
    try {
      await _open.future.timeout(timeout);
    } on TimeoutException {
      throw const PeerLinkException(PeerLinkFailure.noRoute, 'Timed out');
    }
  }

  @override
  Future<void> send(Uint8List data) async {
    final channel = _channel;
    if (channel == null || _closing) throw const PeerLinkException(PeerLinkFailure.closed);
    if (data.length > PeerLink.maxMessageBytes) throw ArgumentError('Message too large');
    // Hỏi bộ đệm thật của libwebrtc sau mỗi khoảng 512 KiB đã gửi.
    if (++_sendsSinceCheck >= 8) {
      _sendsSinceCheck = 0;
      var buffered = await channel.getBufferedAmount();
      while (buffered > _highWater) {
        if (_closing) throw const PeerLinkException(PeerLinkFailure.closed);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        buffered = await channel.getBufferedAmount();
        if (buffered <= _lowWater) break;
      }
    }
    try {
      await channel.send(RTCDataChannelMessage.fromBinary(data));
    } catch (e) {
      throw PeerLinkException(PeerLinkFailure.closed, '$e');
    }
  }

  @override
  Future<void> close() async {
    if (_closing) return;
    _closing = true;
    _disconnectTimer?.cancel();
    if (!_open.isCompleted) {
      _open.completeError(const PeerLinkException(PeerLinkFailure.closed));
      _open.future.ignore();
    }
    try {
      await _channel?.close();
    } catch (_) {}
    try {
      await _pc.close();
      await _pc.dispose();
    } catch (_) {}
    if (!_messages.isClosed) unawaited(_messages.close());
    if (!_closed.isCompleted) _closed.complete();
  }
}
