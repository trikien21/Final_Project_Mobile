class UtcDateRange {
  final DateTime startInclusiveUtc;
  final DateTime endExclusiveUtc;

  const UtcDateRange({
    required this.startInclusiveUtc,
    required this.endExclusiveUtc,
  });

  /// Kiểm tra một thời điểm UTC có nằm trong nửa khoảng [start, end) hay không.
  bool containsUtc(DateTime instantUtc) {
    final utc = instantUtc.toUtc();
    return !utc.isBefore(startInclusiveUtc) && utc.isBefore(endExclusiveUtc);
  }
}

class DateRangeHelper {
  static const Duration _vnOffset = Duration(hours: 7);

  /// Quy đổi khoảng ngày lịch theo giờ Việt Nam (UTC+7) sang nửa khoảng UTC
  /// [start 00:00:00+07:00, (end + 1 ngày) 00:00:00+07:00) để không sót đơn cuối ngày.
  static UtcDateRange vnDayRangeToUtc(
    DateTime startVnDate,
    DateTime endVnDate,
  ) {
    final startDay = DateTime.utc(
      startVnDate.year,
      startVnDate.month,
      startVnDate.day,
    );
    final endDay = DateTime.utc(
      endVnDate.year,
      endVnDate.month,
      endVnDate.day,
    );

    if (startDay.isAfter(endDay)) {
      throw ArgumentError('Ngày bắt đầu không được sau ngày kết thúc.');
    }

    final startInclusiveUtc = startDay.subtract(_vnOffset);
    final endExclusiveUtc = endDay.add(const Duration(days: 1)).subtract(_vnOffset);

    return UtcDateRange(
      startInclusiveUtc: startInclusiveUtc,
      endExclusiveUtc: endExclusiveUtc,
    );
  }

  /// Chuyển đổi một thời điểm UTC sang giờ Việt Nam (UTC+7) để hiển thị.
  static DateTime toVnTime(DateTime utcTime) {
    return utcTime.toUtc().add(_vnOffset);
  }
}
