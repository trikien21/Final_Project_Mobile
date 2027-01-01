import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';

void main() {
  group('VndFormatter', () {
    test('formats positive, zero, and negative integers correctly', () {
      expect(VndFormatter.format(0), '0đ');
      expect(VndFormatter.format(500), '500đ');
      expect(VndFormatter.format(15000), '15.000đ');
      expect(VndFormatter.format(115000), '115.000đ');
      expect(VndFormatter.format(1250000), '1.250.000đ');
      expect(VndFormatter.format(-15000), '-15.000đ');
    });
  });

  group('DateRangeHelper', () {
    test('converts VN calendar day range to half-open UTC range', () {
      final range = DateRangeHelper.vnDayRangeToUtc(
        DateTime(2026, 5, 10),
        DateTime(2026, 5, 10),
      );

      // 2026-05-10 00:00:00+07:00 == 2026-05-09 17:00:00Z
      expect(range.startInclusiveUtc, DateTime.utc(2026, 5, 9, 17, 0, 0));
      // 2026-05-11 00:00:00+07:00 == 2026-05-10 17:00:00Z
      expect(range.endExclusiveUtc, DateTime.utc(2026, 5, 10, 17, 0, 0));

      // 2026-05-10 23:59:59.500+07:00 == 2026-05-10 16:59:59.500Z (included)
      expect(
        range.containsUtc(DateTime.utc(2026, 5, 10, 16, 59, 59, 500)),
        isTrue,
      );
      // 2026-05-11 00:00:00.000+07:00 == 2026-05-10 17:00:00.000Z (excluded)
      expect(
        range.containsUtc(DateTime.utc(2026, 5, 10, 17, 0, 0, 0)),
        isFalse,
      );
    });

    test('throws ArgumentError when start date is after end date', () {
      expect(
        () => DateRangeHelper.vnDayRangeToUtc(
          DateTime(2026, 5, 15),
          DateTime(2026, 5, 10),
        ),
        throwsArgumentError,
      );
    });

    test('converts UTC instant to VN time (UTC+7)', () {
      final vn = DateRangeHelper.toVnTime(DateTime.utc(2026, 5, 10, 16, 30));
      expect(vn, DateTime.utc(2026, 5, 10, 23, 30));
    });
  });

  group('Enums', () {
    test('round-trips dbValue for all core enums', () {
      for (final value in UserRole.values) {
        expect(UserRole.fromDbValue(value.dbValue), value);
      }
      for (final value in OrderStatus.values) {
        expect(OrderStatus.fromDbValue(value.dbValue), value);
      }
      for (final value in PaymentMethod.values) {
        expect(PaymentMethod.fromDbValue(value.dbValue), value);
      }
      for (final value in PaymentStatus.values) {
        expect(PaymentStatus.fromDbValue(value.dbValue), value);
      }
      for (final value in PaymentTxnType.values) {
        expect(PaymentTxnType.fromDbValue(value.dbValue), value);
      }
    });

    test('throws ArgumentError for unknown dbValue', () {
      expect(() => OrderStatus.fromDbValue('unknown'), throwsArgumentError);
    });
  });
}
