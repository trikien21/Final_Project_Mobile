class VndFormatter {
  /// Định dạng số nguyên VNĐ theo kiểu dấu chấm phân cách nghìn.
  /// Ví dụ: 115000 -> "115.000đ", 0 -> "0đ", -15000 -> "-15.000đ".
  static String format(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && (remaining - 1) % 3 == 0) {
        buffer.write('.');
      }
    }

    return '${isNegative ? '-' : ''}${buffer.toString()}đ';
  }
}
