import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/grouped_card.dart';
import '../../domain/relay_models.dart';
import 'widgets/settings_widgets.dart';
import 'widgets/user_relay_dialogs.dart';
import '../../l10n/l10n.dart';

/// Module 5: màn "Relay đang dùng" (mở từ Cài đặt > Trạng thái).
///
/// Haha tự chọn relay (5 relay có sẵn, cộng relay tìm được mỗi tuần từ
/// nostr.watch). Module 8: người dùng tự thêm được tối đa
/// [RelayLimits.maxUserRelays] relay của mình (mục "Relay bạn thêm") và bỏ
/// chúng đi; relay có sẵn và relay tự tìm thì không sửa được.
class RelaysPage extends StatefulWidget {
  const RelaysPage({super.key});

  /// 26/11/2026: how often the relays the user added are pinged while the
  /// page is open (for their latency dot).
  static const Duration pingEvery = Duration(seconds: 15);

  @override
  State<RelaysPage> createState() => _RelaysPageState();
}

class _RelaysPageState extends State<RelaysPage> {
  Timer? _ping;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ping != null) return;
    final relays = AppScope.of(context).relays;
    unawaited(relays.pingUserRelays().catchError((Object _) {}));
    _ping = Timer.periodic(RelaysPage.pingEvery, (_) {
      unawaited(relays.pingUserRelays().catchError((Object _) {}));
    });
  }

  @override
  void dispose() {
    _ping?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overlay = (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: p.groupedBackground,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        backgroundColor: p.groupedBackground,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _TopBar(),
              Expanded(
                child: ValueListenableBuilder<RelayOverview>(
                  valueListenable: s.relays.overview,
                  builder: (context, overview, _) => _RelayList(overview: overview),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 46),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2, right: 16),
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: l10n.back,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(LucideIcons.chevronLeft, size: 28, color: AppPalette.of(context).accent),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.relaysInUse,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelayList extends StatelessWidget {
  const _RelayList({required this.overview});

  final RelayOverview overview;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final builtIn = overview.relays.where((r) => r.origin == RelayOrigin.builtIn).toList();
    final mine = overview.relays.where((r) => r.origin == RelayOrigin.user).toList();
    final found = overview.relays
        .where((r) => r.origin != RelayOrigin.builtIn && r.origin != RelayOrigin.user)
        .toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        const SizedBox(height: 6),
        GroupedCard(
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: SettingsRow(
                key: const Key('relays-summary'),
                leading: StatusDot(color: _summaryColor(overview)),
                title: l10n.connectedToRelays(overview.connectedCount, overview.relays.length),
                subtitle: _routeText(overview),
              ),
            ),
            SettingsRow(
              key: const Key('relays-update'),
              leading: overview.updating
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: AppPalette.of(context).accent),
                    )
                  : const RowIcon(LucideIcons.refreshCw),
              title: overview.updating ? l10n.lookingForNewRelays : l10n.updatesItselfEveryWeek,
              subtitle: _updateText(overview),
            ),
          ],
        ),
        SectionHeader(l10n.builtInRelays(builtIn.length)),
        _RelayCard(relays: builtIn, emptyText: l10n.noRelays),
        SectionHeader(l10n.yourRelays(mine.length, RelayLimits.maxUserRelays)),
        _UserRelayCard(relays: mine),
        SectionHeader(l10n.foundRelays(found.length)),
        _RelayCard(
          relays: found,
          emptyText: overview.updating
              ? l10n.lookingForFastRelaysOnNostr
              : l10n.noRelayFasterThan1000Ms,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(34, 14, 34, 0),
          child: Text(
            l10n.hahaAlwaysUsesIts5Built,
            style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
          ),
        ),
        if (overview.viaTor)
          Padding(
            key: const Key('relays-tor-scope'),
            padding: const EdgeInsets.fromLTRB(34, 10, 34, 0),
            child: Text(
              l10n.theTorNetworkIsOnlyUsed,
              style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
            ),
          ),
      ],
    );
  }

  static Color _summaryColor(RelayOverview o) {
    if (o.viaTor && o.torState == TorState.failed) return AppColors.danger;
    if (o.viaTor && o.torState == TorState.starting) return AppColors.warning;
    if (o.connectedCount >= 5 || (o.connectedCount > 0 && o.connectedCount == o.relays.length)) {
      return AppColors.success;
    }
    return o.connectedCount > 0 ? AppColors.warning : AppColors.danger;
  }

  static String _routeText(RelayOverview o) {
    if (!o.viaTor) return l10n.directConnectionToRelays;
    switch (o.torState) {
      case TorState.on:
        return l10n.throughTheTorNetworkRelaysCannot;
      case TorState.starting:
        return l10n.connectingToTheTorNetworkThe2;
      case TorState.failed:
        return l10n.cannotReachTheTorNetworkYet;
      case TorState.off:
        return l10n.throughTheTorNetwork;
    }
  }

  static String _updateText(RelayOverview o) {
    final last = o.lastUpdate;
    final next = o.nextUpdate;
    final parts = <String>[
      last == null ? l10n.neverUpdated : l10n.lastTime(TimeFormat.expiry(last)),
      if (next != null && !o.updating) l10n.nextTime(_date(next)),
      if (last != null && !o.nostrWatchReached) l10n.lastTimeNostrWatchCouldNot,
    ];
    return parts.join('\n');
  }

  static String _date(DateTime t) {
    final l = t.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(l.day)}/${two(l.month)}/${l.year}';
  }
}

class _RelayCard extends StatelessWidget {
  const _RelayCard({required this.relays, required this.emptyText});

  final List<RelayView> relays;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (relays.isEmpty) {
      return GroupedCard(children: <Widget>[SettingsRow(title: emptyText)]);
    }
    return GroupedCard(
      dividerIndent: 56,
      children: <Widget>[for (final relay in relays) _RelayRow(relay: relay)],
    );
  }
}

/// Module 8: relay người dùng tự thêm, mỗi dòng có nút bỏ, cuối là "Thêm
/// relay" (khi chưa đủ [RelayLimits.maxUserRelays]).
class _UserRelayCard extends StatelessWidget {
  const _UserRelayCard({required this.relays});

  final List<RelayView> relays;

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final url = await showAddRelayDialog(context);
    if (url == null) return;
    final host = RelayView(
      url: url,
      origin: RelayOrigin.user,
      state: RelayLinkState.connecting,
    ).host;
    messenger.showSnackBar(SnackBar(content: Text(l10n.relayAdded(host))));
  }

  Future<void> _remove(BuildContext context, RelayView relay) async {
    final messenger = ScaffoldMessenger.of(context);
    final relays = AppScope.of(context).relays;
    if (!await confirmRemoveRelay(context, relay.host)) return;
    try {
      await relays.removeUserRelay(relay.url);
      messenger.showSnackBar(SnackBar(content: Text(l10n.relayRemoved(relay.host))));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.couldNotRemoveTheRelayTry)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final full = relays.length >= RelayLimits.maxUserRelays;
    return GroupedCard(
      dividerIndent: 56,
      children: <Widget>[
        for (final relay in relays)
          _RelayRow(
            relay: relay,
            trailing: IconButton(
              key: ValueKey<String>('relay-remove-${relay.url}'),
              tooltip: l10n.removeRelay(relay.host),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              onPressed: () => _remove(context, relay),
              icon: Icon(LucideIcons.trash2, size: 20, color: p.textSecondary),
            ),
          ),
        MergeSemantics(
          child: SettingsRow(
            key: const Key('relays-add'),
            leading: const RowIcon(LucideIcons.plus),
            title: full ? l10n.relaysAddedAlready(RelayLimits.maxUserRelays) : l10n.addRelay,
            titleColor: full ? null : AppPalette.of(context).accent,
            subtitle: full ? l10n.removeARelayToAddAnother : null,
            enabled: !full,
            onTap: full ? null : () => _add(context),
          ),
        ),
      ],
    );
  }
}

class _RelayRow extends StatelessWidget {
  const _RelayRow({required this.relay, this.trailing});

  final RelayView relay;

  /// Module 8: nút bỏ của relay tự thêm.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (color, state) = switch (relay.state) {
      RelayLinkState.connected => (AppColors.success, l10n.connected),
      RelayLinkState.connecting => (AppColors.warning, l10n.connecting2),
      RelayLinkState.offline => (AppColors.danger, l10n.notConnected),
    };
    final latency = relay.latencyMs;
    final details = <String>[
      state,
      if (latency != null && latency > 0) '$latency ms',
      if (relay.origin == RelayOrigin.nostrWatch) 'nostr.watch',
      if (relay.origin == RelayOrigin.backup) l10n.backup,
    ];
    final row = SettingsRow(
      key: ValueKey<String>('relay-${relay.url}'),
      leading: StatusDot(color: color),
      title: relay.host,
      // 26/11/2026: green < 200 ms, yellow 200-1000 ms, red > 1000 ms.
      titleBadge: relay.origin == RelayOrigin.user ? LatencyBadge(ms: latency) : null,
      subtitle: details.join(' · '),
      trailing: trailing,
    );
    // Có nút bỏ: không gộp ngữ nghĩa, để nút đọc riêng được.
    return trailing == null ? MergeSemantics(child: row) : row;
  }
}

/// 26/11/2026: small latency dot (and "123 ms") after the name of a relay
/// the user added: green under 200 ms, yellow 200-1000 ms, red over
/// 1000 ms or no answer.
class LatencyBadge extends StatelessWidget {
  const LatencyBadge({super.key, required this.ms});

  final int? ms;

  @override
  Widget build(BuildContext context) {
    final level = latencyLevelOf(ms);
    final color = switch (level) {
      LatencyLevel.good => AppColors.success,
      LatencyLevel.fair => AppColors.warning,
      LatencyLevel.poor || LatencyLevel.unknown => AppColors.danger,
    };
    final label = ms == null ? l10n.latencyNone : l10n.latencyMs(ms!);
    return Semantics(
      label: label,
      child: Row(
        key: Key('latency-${level.name}'),
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(width: 6),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          ExcludeSemantics(
            child: Text(
              label,
              style: AppTextStyles.rowSubtitle.copyWith(color: color, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
