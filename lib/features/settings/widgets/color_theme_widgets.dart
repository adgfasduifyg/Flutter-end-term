import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/color_theme.dart';
import '../../../l10n/l10n.dart';

/// Module 10: a round sample of a colour theme (solid or gradient).
class ThemeSwatch extends StatelessWidget {
  const ThemeSwatch({super.key, required this.theme, this.size = 28, this.selected = false});

  final ColorTheme theme;
  final double size;

  /// Draws a ring around the sample and a check on it.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final fill = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.accent,
        gradient: theme.isGradient ? themeGradient(theme.colors, theme.direction) : null,
      ),
      child: selected ? Icon(LucideIcons.check, size: size * 0.45, color: Colors.white) : null,
    );
    if (!selected) return fill;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: theme.accent, width: 2),
        color: p.card,
      ),
      child: fill,
    );
  }
}

/// Opens the colour picker; returns the chosen colour (already made
/// [ColorTheme.readable]) or null when cancelled.
Future<Color?> showColorPicker(BuildContext context, {required Color initial}) {
  return showModalBottomSheet<Color>(
    context: context,
    isScrollControlled: true,
    builder: (_) => ColorPickerSheet(initial: initial),
  );
}

/// Hue, saturation and brightness sliders plus a hex field. Colours too light
/// for white text or too dark for the black theme are adjusted, and the sheet
/// says so.
class ColorPickerSheet extends StatefulWidget {
  const ColorPickerSheet({super.key, required this.initial});

  final Color initial;

  @override
  State<ColorPickerSheet> createState() => _ColorPickerSheetState();
}

class _ColorPickerSheetState extends State<ColorPickerSheet> {
  late HSVColor _hsv = HSVColor.fromColor(widget.initial);
  late final TextEditingController _hex = TextEditingController(
    text: ColorTheme.hexOf(widget.initial).toUpperCase(),
  );
  bool _hexInvalid = false;

  Color get _picked => _hsv.toColor();

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _set(HSVColor hsv) {
    setState(() {
      _hsv = hsv;
      _hexInvalid = false;
      _hex.text = ColorTheme.hexOf(hsv.toColor()).toUpperCase();
    });
  }

  void _onHex(String text) {
    final c = ColorTheme.parseHex(text);
    setState(() {
      _hexInvalid = c == null;
      if (c != null) _hsv = HSVColor.fromColor(c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final picked = _picked;
    final result = ColorTheme.readable(picked);
    final adjusted = result.toARGB32() != (picked.toARGB32() | 0xFF000000);
    final label = AppTextStyles.rowSubtitle.copyWith(color: p.textSecondary);
    Widget track(String name, Key key, double value, List<Color> colors, ValueChanged<double> on) {
      return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(name, style: label),
            const SizedBox(height: 6),
            HsvTrack(key: key, label: name, value: value, colors: colors, onChanged: on),
          ],
        ),
      );
    }

    final h = _hsv.hue;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimens.pagePadding,
          16,
          AppDimens.pagePadding,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.colorPickerTitle,
                        style: AppTextStyles.pageTitle.copyWith(color: p.textPrimary),
                      ),
                    ),
                  ),
                  Container(
                    key: const Key('color-picker-preview'),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: result, shape: BoxShape.circle),
                  ),
                ],
              ),
              track(l10n.colorPickerHue, const Key('color-picker-hue'), h / 360, <Color>[
                for (var i = 0; i <= 6; i++) HSVColor.fromAHSV(1, i * 60.0 % 360, 1, 1).toColor(),
              ], (v) => _set(_hsv.withHue((v * 360).clamp(0, 359.9)))),
              track(
                l10n.colorPickerSaturation,
                const Key('color-picker-saturation'),
                _hsv.saturation,
                <Color>[
                  HSVColor.fromAHSV(1, h, 0, _hsv.value).toColor(),
                  HSVColor.fromAHSV(1, h, 1, _hsv.value).toColor(),
                ],
                (v) => _set(_hsv.withSaturation(v)),
              ),
              track(
                l10n.colorPickerBrightness,
                const Key('color-picker-brightness'),
                _hsv.value,
                <Color>[Colors.black, HSVColor.fromAHSV(1, h, _hsv.saturation, 1).toColor()],
                (v) => _set(_hsv.withValue(v)),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('color-picker-hex'),
                controller: _hex,
                maxLength: 7,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
                ],
                decoration: InputDecoration(
                  labelText: l10n.colorPickerHex,
                  prefixText: '#',
                  counterText: '',
                  errorText: _hexInvalid ? l10n.colorPickerHexInvalid : null,
                ),
                onChanged: _onHex,
              ),
              if (adjusted)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    l10n.colorPickerAdjusted,
                    key: const Key('color-picker-adjusted'),
                    style: label,
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('color-picker-done'),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: _hexInvalid ? null : () => Navigator.of(context).pop(result),
                      child: Text(l10n.done),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded bar painted with [colors] and a white thumb at [value] (0-1).
/// Drag or tap to change; screen readers get it as a slider.
class HsvTrack extends StatelessWidget {
  const HsvTrack({
    super.key,
    required this.label,
    required this.value,
    required this.colors,
    required this.onChanged,
  });

  final String label;
  final double value;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  static const double height = 28;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: label,
      value: '${(v * 100).round()}%',
      increasedValue: '${((v + 0.05).clamp(0.0, 1.0) * 100).round()}%',
      decreasedValue: '${((v - 0.05).clamp(0.0, 1.0) * 100).round()}%',
      onIncrease: () => onChanged((v + 0.05).clamp(0.0, 1.0)),
      onDecrease: () => onChanged((v - 0.05).clamp(0.0, 1.0)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          void at(Offset local) =>
              onChanged(((local.dx - height / 2) / (width - height)).clamp(0.0, 1.0));
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => at(d.localPosition),
            onHorizontalDragStart: (d) => at(d.localPosition),
            onHorizontalDragUpdate: (d) => at(d.localPosition),
            child: SizedBox(
              height: height + 16,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  Container(
                    height: height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(height / 2),
                      gradient: LinearGradient(colors: colors),
                    ),
                  ),
                  Positioned(
                    left: v * (width - height),
                    child: Container(
                      width: height,
                      height: height,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(color: Color(0x40000000), blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
