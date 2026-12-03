/// Kích thước file dễ đọc, theo hệ thập phân như Android hiển thị
/// (1 KB = 1 000 byte) và dấu phẩy thập phân của tiếng Việt: "850 KB",
/// "1,2 MB", "500 MB".
class FileSizeFormat {
  FileSizeFormat._();

  static const List<String> _units = <String>['KB', 'MB', 'GB'];

  static String format(int bytes) {
    if (bytes < 1000) return '${bytes < 0 ? 0 : bytes} B';
    var value = bytes / 1000;
    var unit = 0;
    while (true) {
      // Một chữ số thập phân dưới 100 ("1,2 MB"), số tròn từ 100 trở lên.
      final rounded = value < 100 ? (value * 10).round() / 10 : value.roundToDouble();
      // 999,96 KB làm tròn thành 1000 KB: chuyển lên đơn vị lớn hơn.
      if (rounded >= 1000 && unit < _units.length - 1) {
        value /= 1000;
        unit++;
        continue;
      }
      return '${_number(rounded)} ${_units[unit]}';
    }
  }

  /// "1.0" -> "1", "1.2" -> "1,2".
  static String _number(double value) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }
}
