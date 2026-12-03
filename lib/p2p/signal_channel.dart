import 'package:flutter/foundation.dart';

import '../domain/chat_models.dart';
import '../messaging/messaging_engine.dart';

export '../messaging/messaging_engine.dart' show IncomingSignal;

/// Module 7: đường gửi tín hiệu (signaling) giữa hai app Haha để dựng kết
/// nối thẳng: qua relay Nostr, trong gift wrap tạm (kind 21059) mà relay
/// không lưu. Bản thật là `MessagingServiceImpl`; kiểm thử nối hai máy giả
/// với nhau trong bộ nhớ.
abstract class SignalChannel {
  /// Tín hiệu nhận được (người gửi đã được kiểm tra chữ ký, không bị chặn).
  Stream<IncomingSignal> get signals;

  /// Gửi [content] (JSON, xem `P2pSignal`) cho [peerPubkey]. True khi một
  /// relay đã nhận; false khi chưa kết nối relay.
  Future<bool> sendSignal(String peerPubkey, String content);

  /// Trạng thái kết nối relay: kết nối lại (đổi mạng) là lúc thử nối thẳng
  /// lại.
  ValueListenable<ConnectionStatus> get connectionStatus;
}
