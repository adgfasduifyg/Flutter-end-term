import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/grouped_card.dart';
import '../../core/widgets/primary_button.dart';
import '../../domain/color_theme.dart';
import '../../domain/services.dart';
import '../../l10n/l10n.dart';
import 'widgets/color_theme_widgets.dart';
import 'widgets/settings_widgets.dart';

/// Module 10 (27/11/2026): "Màu giao diện" (Cài đặt > Giao diện). The user
/// picks a solid colour or a gradient of 2-3 colours, from presets or their
/// own colours, and the gradient's direction. Every choice is saved and
/// applied at once; the preview at the top shows bubbles and a button.
class ColorThemePage extends StatelessWidget {
  const ColorThemePage({super.key});

  /// Module 10: names of [ColorTheme.solidPresets], in the same order.
  static List<String> solidNames() => <String>[
    l10n.colorThemeHahaBlue,
    l10n.themeBlue,
    l10n.themeIndigo,
    l10n.themePurple,
    l10n.themePink,
    l10n.themeRed,
    l10n.themeOrange,
    l10n.themeGreen,
    l10n.themeTeal,
    l10n.themeSlate,
  ];

  /// Names of [ColorTheme.gradientPresets], in the same order.
  static List<String> gradientNames() => <String>[
    l10n.themeHahaSky,
    l10n.themeViolet,
    l10n.themeSunset,
    l10n.themeForest,
    l10n.themeBerry,
    l10n.themeAurora,
    l10n.themeOcean,
    l10n.themeNight,
  ];

  /// A second colour for a new gradient: [c] turned 40° round the colour
  /// wheel.
  static Color nextColor(Color c) {
    final hsl = HSLColor.fromColor(c);
    return ColorTheme.readable(hsl.withHue((hsl.hue + 40) % 360).toColor());
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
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
                child: ValueListenableBuilder<ColorTheme>(
                  valueListenable: settings.colorTheme,
                  builder: (context, theme, _) => _Body(settings: settings, theme: theme),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.settings, required this.theme});

  final SettingsService settings;
  final ColorTheme theme;

  Future<void> _set(ColorTheme t) => settings.setColorTheme(t);

  Future<void> _pickSolid(BuildContext context) async {
    final c = await showColorPicker(context, initial: theme.accent);
    if (c != null) await _set(ColorTheme.solid(c));
  }

  Future<void> _editStop(BuildContext context, int i) async {
    final c = await showColorPicker(context, initial: theme.colors[i]);
    if (c == null) return;
    final colors = List<Color>.of(theme.colors)..[i] = c;
    await _set(ColorTheme.gradient(colors, direction: theme.direction));
  }

  Future<void> _addStop() => _set(
    ColorTheme.gradient(<Color>[
      ...theme.colors,
      ColorThemePage.nextColor(theme.colors.last),
    ], direction: theme.direction),
  );

  Future<void> _removeStop(int i) {
    final colors = List<Color>.of(theme.colors)..removeAt(i);
    return _set(ColorTheme.gradient(colors, direction: theme.direction));
  }

  void _setKind(int index) {
    final gradient = index == 1;
    if (gradient == theme.isGradient) return;
    _set(
      gradient
          ? ColorTheme.gradient(<Color>[theme.accent, ColorThemePage.nextColor(theme.accent)])
          : ColorTheme.solid(theme.accent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final note = AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary);
    final presets = theme.isGradient ? ColorTheme.gradientPresets : ColorTheme.solidPresets;
    bool samePreset(ColorTheme preset) =>
        theme.isGradient ? preset.withDirection(theme.direction) == theme : preset == theme;
    final isPreset = presets.any(samePreset);
    final names = theme.isGradient ? ColorThemePage.gradientNames() : ColorThemePage.solidNames();
    final inUse = presets.indexWhere(samePreset);
    final inUseName = inUse >= 0
        ? names[inUse]
        : (theme.isGradient ? l10n.colorThemeCustomGradient : l10n.colorThemeCustomSolid);
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(34, 10, 34, 0),
          child: Text(l10n.colorThemeIntro, style: note),
        ),
        SectionHeader(l10n.colorThemePreview),
        const _Preview(),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(AppDimens.radius),
            ),
            child: SegmentedPill(
              key: const Key('color-theme-kind'),
              labels: <String>[l10n.colorThemeSolid, l10n.colorThemeGradient],
              selected: theme.isGradient ? 1 : 0,
              trackColor: p.field,
              hitPadding: const EdgeInsets.all(10),
              onChanged: _setKind,
            ),
          ),
        ),
        SectionHeader(l10n.colorThemePresets),
        GroupedCard(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            // One child: the card would draw a divider between children.
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: <Widget>[
                    for (var i = 0; i < presets.length; i++)
                      _SwatchButton(
                        key: ValueKey<String>('color-preset-${theme.isGradient ? 'g' : 's'}$i'),
                        label: names[i],
                        selected: samePreset(presets[i]),
                        theme: theme.isGradient
                            ? presets[i].withDirection(theme.direction)
                            : presets[i],
                        onTap: () => _set(
                          theme.isGradient ? presets[i].withDirection(theme.direction) : presets[i],
                        ),
                      ),
                    if (!theme.isGradient)
                      _CustomSwatch(
                        key: const Key('color-custom-solid'),
                        current: isPreset ? null : theme,
                        label: l10n.colorThemeCustomSolid,
                        onTap: () => _pickSolid(context),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.colorThemeInUse(inUseName),
                  key: const Key('color-theme-in-use'),
                  style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
                ),
              ],
            ),
          ],
        ),
        if (theme.isGradient) ...<Widget>[
          SectionHeader(l10n.colorThemeColors),
          GroupedCard(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Wrap(
                spacing: 18,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (var i = 0; i < theme.colors.length; i++)
                    _GradientStop(
                      key: ValueKey<String>('color-stop-$i'),
                      index: i,
                      color: theme.colors[i],
                      canRemove: theme.colors.length > ColorTheme.minGradientColors,
                      onEdit: () => _editStop(context, i),
                      onRemove: () => _removeStop(i),
                    ),
                  if (theme.colors.length < ColorTheme.maxGradientColors)
                    _RoundIconButton(
                      key: const Key('color-stop-add'),
                      icon: LucideIcons.plus,
                      label: l10n.colorThemeAddColor,
                      onTap: _addStop,
                    ),
                ],
              ),
            ],
          ),
          SectionHeader(l10n.colorThemeDirection),
          GroupedCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  for (final d in GradientDirection.values)
                    _DirectionButton(
                      direction: d,
                      selected: d == theme.direction,
                      onTap: () => _set(theme.withDirection(d)),
                    ),
                ],
              ),
            ],
          ),
        ],
        if (!theme.isDefault)
          Padding(
            padding: const EdgeInsets.fromLTRB(34, 16, 34, 0),
            child: Center(
              child: TextButton.icon(
                key: const Key('color-theme-reset'),
                onPressed: () => _set(ColorTheme.haha),
                icon: const Icon(LucideIcons.rotateCcw, size: 18),
                label: Text(l10n.colorThemeReset),
              ),
            ),
          ),
      ],
    );
  }
}

/// A received bubble, a sent bubble and a main button on the chat
/// background, in the current theme.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget bubble(String text, bool mine) => Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        decoration: BoxDecoration(
          color: mine ? p.bubbleOut : p.bubbleIn,
          gradient: mine ? p.bubbleOutGradient : null,
          borderRadius: BorderRadius.circular(AppDimens.radius),
        ),
        child: Text(text, style: TextStyle(fontSize: 15, color: p.textPrimary)),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.pagePadding),
      child: Container(
        key: const Key('color-theme-preview'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.chatBackground,
          gradient: p.chatGradient,
          borderRadius: BorderRadius.circular(24),
          // Visible on the black dark theme too.
          border: Border.all(color: p.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            bubble(l10n.colorThemePreviewIncoming, false),
            bubble(l10n.colorThemePreviewOutgoing, true),
            const SizedBox(height: 4),
            ExcludeSemantics(
              child: PrimaryButton(label: l10n.colorThemePreviewButton, onPressed: () {}),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwatchButton extends StatelessWidget {
  const _SwatchButton({
    super.key,
    required this.theme,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ColorTheme theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: ThemeSwatch(theme: theme, size: 40, selected: selected),
          ),
        ),
      ),
    );
  }
}

/// "Tự chọn": a pipette circle, or the user's own colour once picked.
class _CustomSwatch extends StatelessWidget {
  const _CustomSwatch({super.key, required this.current, required this.label, required this.onTap});

  final ColorTheme? current;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final own = current;
    return Semantics(
      button: true,
      selected: own != null,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: own != null
                ? ThemeSwatch(theme: own, size: 40, selected: true)
                : Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: p.field),
                    child: Icon(
                      LucideIcons.pipette,
                      size: 20,
                      color: AppPalette.of(context).accent,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _GradientStop extends StatelessWidget {
  const _GradientStop({
    super.key,
    required this.index,
    required this.color,
    required this.canRemove,
    required this.onEdit,
    required this.onRemove,
  });

  final int index;
  final Color color;
  final bool canRemove;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final n = index + 1;
    final circle = Semantics(
      button: true,
      label: '${l10n.colorThemeColorN(n)}, #${ColorTheme.hexOf(color).toUpperCase()}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onEdit,
        radius: 28,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const Icon(LucideIcons.pipette, size: 18, color: Colors.white),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: 64,
          height: 56,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(left: 8, top: 4, child: circle),
              // 28/11/2026: "×" sits on the circle it removes.
              if (canRemove)
                Positioned(
                  right: -8,
                  top: -10,
                  child: Semantics(
                    button: true,
                    label: l10n.colorThemeRemoveColor(n),
                    excludeSemantics: true,
                    child: InkResponse(
                      key: ValueKey<String>('color-stop-remove-$index'),
                      onTap: onRemove,
                      radius: 20,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: p.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.divider, width: 1.5),
                          ),
                          child: Icon(LucideIcons.x, size: 14, color: p.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.colorThemeColorN(n),
          style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: p.field, shape: BoxShape.circle),
              child: Icon(icon, size: 22, color: AppPalette.of(context).accent),
            ),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _DirectionButton extends StatelessWidget {
  const _DirectionButton({required this.direction, required this.selected, required this.onTap});

  final GradientDirection direction;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final (icon, label) = switch (direction) {
      GradientDirection.diagonal => (LucideIcons.arrowDownRight, l10n.gradientDiagonal),
      GradientDirection.horizontal => (LucideIcons.arrowRight, l10n.gradientHorizontal),
      GradientDirection.vertical => (LucideIcons.arrowDown, l10n.gradientVertical),
      GradientDirection.diagonalUp => (LucideIcons.arrowUpRight, l10n.gradientDiagonalUp),
    };
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        key: ValueKey<String>('color-direction-${direction.name}'),
        onTap: onTap,
        radius: 30,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppPalette.of(context).accent : p.field,
            gradient: selected ? AppPalette.of(context).accentGradient : null,
          ),
          child: Icon(icon, size: 22, color: selected ? Colors.white : p.textSecondary),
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
                  l10n.colorTheme,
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
