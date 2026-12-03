#!/usr/bin/env python3
"""Module 9: vẽ 4 biểu tượng ngụy trang của Haha (Notepad, Weather, Calendar,
Recorder) từ một bản mô tả hình học duy nhất, rồi xuất ra:

- Android: biểu tượng thích ứng (adaptive icon) cho mỗi lựa chọn, gồm lớp
  nền, lớp hình và lớp đơn sắc (themed icons, Android 13+), trong
  android/app/src/main/res/.
- Flutter: lib/features/settings/widgets/app_icon_art.dart, vẽ đúng các hình
  đó để xem trước trong màn "Biểu tượng ứng dụng".

Toạ độ theo khung 108 x 108 của adaptive icon: phần nhìn thấy là 18..90, vùng
an toàn là hình tròn bán kính 33 quanh (54, 54).

Chạy lại sau khi sửa: python3 tool/generate_app_icons.py (từ thư mục dự án).
"""

import math
import os
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')
DART = os.path.join(ROOT, 'lib', 'features', 'settings', 'widgets', 'app_icon_art.dart')

BLACK = '#000000'
WHITE = '#FFFFFF'

# Hình cơ bản:
#   ('rrect', x, y, w, h, r, color)           hình chữ nhật bo góc, tô kín
#   ('srrect', x, y, w, h, r, width, color)   viền hình chữ nhật bo góc
#   ('circle', cx, cy, r, color)              hình tròn tô kín
#   ('scircle', cx, cy, r, width, color)      viền tròn
#   ('line', x1, y1, x2, y2, width, color)    đoạn thẳng, đầu tròn
#   ('arc', cx, cy, r, start, sweep, width, color)  cung tròn (độ, chiều kim
#                                             đồng hồ, 0 = bên phải), đầu tròn
ICONS = {
    'notepad': {
        'label': 'Notepad',
        'bg': ('#FFD54F', '#FFB300'),
        'fg': [
            ('rrect', 35, 28, 38, 52, 6, WHITE),
            ('rrect', 35, 28, 38, 11, 6, '#FF8F00'),
            ('rrect', 35, 33, 38, 6, 0, '#FF8F00'),
            ('line', 42, 48, 66, 48, 3, '#FFCA28'),
            ('line', 42, 56, 66, 56, 3, '#FFCA28'),
            ('line', 42, 64, 66, 64, 3, '#FFCA28'),
            ('line', 42, 72, 58, 72, 3, '#FFCA28'),
        ],
        'mono': [
            ('srrect', 36.75, 29.75, 34.5, 48.5, 5, 3.5, BLACK),
            ('rrect', 35, 28, 38, 11, 6, BLACK),
            ('line', 42, 48, 66, 48, 3, BLACK),
            ('line', 42, 56, 66, 56, 3, BLACK),
            ('line', 42, 64, 66, 64, 3, BLACK),
            ('line', 42, 72, 58, 72, 3, BLACK),
        ],
    },
    'weather': {
        'label': 'Weather',
        'bg': ('#4FC3F7', '#1E88E5'),
        'fg': [
            ('circle', 64, 44, 13, '#FFD54F'),
            ('circle', 47, 59, 10, WHITE),
            ('circle', 58, 54, 13, WHITE),
            ('circle', 69, 62, 9, WHITE),
            ('rrect', 36, 59, 43, 16, 8, WHITE),
        ],
        'mono': [
            ('scircle', 64, 44, 11.25, 3.5, BLACK),
            ('circle', 47, 59, 10, BLACK),
            ('circle', 58, 54, 13, BLACK),
            ('circle', 69, 62, 9, BLACK),
            ('rrect', 36, 59, 43, 16, 8, BLACK),
        ],
    },
    'calendar': {
        'label': 'Calendar',
        'bg': ('#EF5350', '#D32F2F'),
        'fg': [
            ('rrect', 31, 32, 46, 45, 7, WHITE),
            ('rrect', 31, 32, 46, 12, 7, '#FFCDD2'),
            ('rrect', 31, 38, 46, 6, 0, '#FFCDD2'),
            ('rrect', 40, 27, 5, 11, 2.5, '#B71C1C'),
            ('rrect', 63, 27, 5, 11, 2.5, '#B71C1C'),
        ] + [
            ('rrect', 37 + col * 9.5, 49 + row * 8.5, 6, 6, 1.5,
             '#E53935' if (col, row) == (2, 1) else '#90A4AE')
            for row in range(3) for col in range(4)
        ],
        'mono': [
            ('srrect', 32.75, 33.75, 42.5, 41.5, 5.5, 3.5, BLACK),
            ('rrect', 31, 32, 46, 12, 7, BLACK),
            ('rrect', 40, 27, 5, 11, 2.5, BLACK),
            ('rrect', 63, 27, 5, 11, 2.5, BLACK),
        ] + [
            ('rrect', 37 + col * 9.5, 49 + row * 8.5, 6, 6, 1.5, BLACK)
            for row in range(3) for col in range(4)
        ],
    },
    'recorder': {
        'label': 'Recorder',
        'bg': ('#37474F', '#141C21'),
        'fg': [
            ('rrect', 46, 28, 16, 30, 8, WHITE),
            ('arc', 54, 46, 15, 0, 180, 4, WHITE),
            ('line', 54, 61, 54, 71, 4, WHITE),
            ('line', 45, 72, 63, 72, 4, WHITE),
            ('circle', 72, 31, 5, '#FF5252'),
        ],
        'mono': [
            ('rrect', 46, 28, 16, 30, 8, BLACK),
            ('arc', 54, 46, 15, 0, 180, 4, BLACK),
            ('line', 54, 61, 54, 71, 4, BLACK),
            ('line', 45, 72, 63, 72, 4, BLACK),
            ('circle', 72, 31, 5, BLACK),
        ],
    },
}


def n(v):
    """Số gọn: 35 thay cho 35.0, tối đa 3 chữ số thập phân."""
    text = ('%.3f' % v).rstrip('0').rstrip('.')
    return '0' if text in ('-0', '') else text


def argb(color):
    return '#FF' + color[1:].upper()


def rrect_path(x, y, w, h, r):
    if r <= 0:
        return f'M{n(x)},{n(y)}H{n(x + w)}V{n(y + h)}H{n(x)}Z'
    return (
        f'M{n(x + r)},{n(y)}H{n(x + w - r)}A{n(r)},{n(r)} 0 0 1 {n(x + w)},{n(y + r)}'
        f'V{n(y + h - r)}A{n(r)},{n(r)} 0 0 1 {n(x + w - r)},{n(y + h)}'
        f'H{n(x + r)}A{n(r)},{n(r)} 0 0 1 {n(x)},{n(y + h - r)}'
        f'V{n(y + r)}A{n(r)},{n(r)} 0 0 1 {n(x + r)},{n(y)}Z'
    )


def circle_path(cx, cy, r):
    return (
        f'M{n(cx - r)},{n(cy)}A{n(r)},{n(r)} 0 1 1 {n(cx + r)},{n(cy)}'
        f'A{n(r)},{n(r)} 0 1 1 {n(cx - r)},{n(cy)}Z'
    )


def arc_path(cx, cy, r, start, sweep):
    a0 = math.radians(start)
    a1 = math.radians(start + sweep)
    x0, y0 = cx + r * math.cos(a0), cy + r * math.sin(a0)
    x1, y1 = cx + r * math.cos(a1), cy + r * math.sin(a1)
    large = 1 if abs(sweep) > 180 else 0
    flag = 1 if sweep > 0 else 0
    return f'M{n(x0)},{n(y0)}A{n(r)},{n(r)} 0 {large} {flag} {n(x1)},{n(y1)}'


def vector_path(shape):
    kind = shape[0]
    if kind == 'rrect':
        _, x, y, w, h, r, color = shape
        return f'    <path android:fillColor="{argb(color)}" android:pathData="{rrect_path(x, y, w, h, r)}" />'
    if kind == 'srrect':
        _, x, y, w, h, r, width, color = shape
        return (
            f'    <path android:strokeColor="{argb(color)}" android:strokeWidth="{n(width)}" '
            f'android:pathData="{rrect_path(x, y, w, h, r)}" />'
        )
    if kind == 'circle':
        _, cx, cy, r, color = shape
        return f'    <path android:fillColor="{argb(color)}" android:pathData="{circle_path(cx, cy, r)}" />'
    if kind == 'scircle':
        _, cx, cy, r, width, color = shape
        return (
            f'    <path android:strokeColor="{argb(color)}" android:strokeWidth="{n(width)}" '
            f'android:pathData="{circle_path(cx, cy, r)}" />'
        )
    if kind == 'line':
        _, x1, y1, x2, y2, width, color = shape
        return (
            f'    <path android:strokeColor="{argb(color)}" android:strokeWidth="{n(width)}" '
            f'android:strokeLineCap="round" android:pathData="M{n(x1)},{n(y1)}L{n(x2)},{n(y2)}" />'
        )
    if kind == 'arc':
        _, cx, cy, r, start, sweep, width, color = shape
        return (
            f'    <path android:strokeColor="{argb(color)}" android:strokeWidth="{n(width)}" '
            f'android:strokeLineCap="round" android:pathData="{arc_path(cx, cy, r, start, sweep)}" />'
        )
    raise ValueError(kind)


VECTOR_HEAD = '''<?xml version="1.0" encoding="utf-8"?>
<!-- {comment}
     Generated by tool/generate_app_icons.py: edit the script, not this file. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"{extra}
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
'''


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def android(name, icon):
    top, bottom = icon['bg']
    label = icon['label']
    write(os.path.join(RES, 'drawable', f'ic_disguise_{name}_background.xml'),
          VECTOR_HEAD.format(comment=f'Module 9: "{label}" icon background ({top} to {bottom}).',
                             extra='\n    xmlns:aapt="http://schemas.android.com/aapt"') +
          f'''    <path android:pathData="M0,0h108v108h-108z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:type="linear"
                android:startX="54"
                android:startY="18"
                android:endX="54"
                android:endY="90">
                <item android:color="{argb(top)}" android:offset="0" />
                <item android:color="{argb(bottom)}" android:offset="1" />
            </gradient>
        </aapt:attr>
    </path>
</vector>
''')
    for layer, comment in (('fg', 'picture'), ('mono', 'monochrome layer (themed icons)')):
        suffix = 'foreground' if layer == 'fg' else 'monochrome'
        body = '\n'.join(vector_path(s) for s in icon[layer])
        write(os.path.join(RES, 'drawable', f'ic_disguise_{name}_{suffix}.xml'),
              VECTOR_HEAD.format(comment=f'Module 9: "{label}" icon {comment}.', extra='') +
              body + '\n</vector>\n')
    write(os.path.join(RES, 'mipmap-anydpi-v26', f'ic_disguise_{name}.xml'),
          f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Module 9: "{label}" launcher icon (AppIcons.kt).
     Generated by tool/generate_app_icons.py: edit the script, not this file. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_disguise_{name}_background" />
    <foreground android:drawable="@drawable/ic_disguise_{name}_foreground" />
    <monochrome android:drawable="@drawable/ic_disguise_{name}_monochrome" />
</adaptive-icon>
''')


def dart_color(color):
    return f'Color(0xFF{color[1:].upper()})'


def dart_shape(shape):
    kind = shape[0]
    if kind == 'rrect':
        _, x, y, w, h, r, color = shape
        return (f'    c.drawRRect(RRect.fromLTRBR({n(x)}, {n(y)}, {n(x + w)}, {n(y + h)}, '
                f'const Radius.circular({n(r)})), _fill({dart_color(color)}));')
    if kind == 'srrect':
        _, x, y, w, h, r, width, color = shape
        return (f'    c.drawRRect(RRect.fromLTRBR({n(x)}, {n(y)}, {n(x + w)}, {n(y + h)}, '
                f'const Radius.circular({n(r)})), _stroke({dart_color(color)}, {n(width)}));')
    if kind == 'circle':
        _, cx, cy, r, color = shape
        return f'    c.drawCircle(const Offset({n(cx)}, {n(cy)}), {n(r)}, _fill({dart_color(color)}));'
    if kind == 'scircle':
        _, cx, cy, r, width, color = shape
        return (f'    c.drawCircle(const Offset({n(cx)}, {n(cy)}), {n(r)}, '
                f'_stroke({dart_color(color)}, {n(width)}));')
    if kind == 'line':
        _, x1, y1, x2, y2, width, color = shape
        return (f'    c.drawLine(const Offset({n(x1)}, {n(y1)}), const Offset({n(x2)}, {n(y2)}), '
                f'_stroke({dart_color(color)}, {n(width)}));')
    if kind == 'arc':
        _, cx, cy, r, start, sweep, width, color = shape
        return (f'    c.drawArc(Rect.fromCircle(center: const Offset({n(cx)}, {n(cy)}), radius: {n(r)}), '
                f'{n(math.radians(start))}, {n(math.radians(sweep))}, false, '
                f'_stroke({dart_color(color)}, {n(width)}));')
    raise ValueError(kind)


def dart():
    out = ['''// Generated by tool/generate_app_icons.py: edit the script, not this file.

import 'package:flutter/painting.dart';

import '../../../domain/app_icon.dart';

/// Module 9: màu nền (trên, dưới) của biểu tượng [icon], giống lớp nền của
/// biểu tượng Android. Haha: màu của logo.
(Color, Color) appIconBackground(AppIcon icon) => switch (icon) {
  AppIcon.haha => (const Color(0xFF37BBFE), const Color(0xFF1E96D4)),''']
    for name, icon in ICONS.items():
        top, bottom = icon['bg']
        out.append(f'  AppIcon.{name} => (const {dart_color(top)}, const {dart_color(bottom)}),')
    out.append('''};

/// Module 9: vẽ hình của biểu tượng [icon] (không có nền) trong khung
/// 108 x 108 của adaptive icon. Không vẽ gì cho Haha (dùng logo).
void paintAppIconArt(Canvas c, AppIcon icon) {
  switch (icon) {
    case AppIcon.haha:
      return;''')
    for name in ICONS:
        out.append(f'    case AppIcon.{name}:\n      _{name}(c);')
    out.append('''  }
}

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;
''')
    for name, icon in ICONS.items():
        out.append(f'void _{name}(Canvas c) {{')
        out.extend(dart_shape(s) for s in icon['fg'])
        out.append('}\n')
    write(DART, '\n'.join(out))
    try:
        subprocess.run(['dart', 'format', '-l', '100', DART], check=False, capture_output=True)
    except OSError:
        pass  # Dart không có trong PATH: file vẫn đúng, chỉ chưa định dạng.


def main():
    for name, icon in ICONS.items():
        android(name, icon)
    dart()
    print('ok:', ', '.join(ICONS))


if __name__ == '__main__':
    main()
