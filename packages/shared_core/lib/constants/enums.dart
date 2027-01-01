enum UserRole {
  admin('admin', 'Quản trị viên'),
  customer('customer', 'Khách hàng'),
  shipper('shipper', 'Người giao hàng');

  final String dbValue;
  final String displayLabel;
  const UserRole(this.dbValue, this.displayLabel);

  static UserRole fromDbValue(String value) {
    return UserRole.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => throw ArgumentError('Invalid UserRole: $value'),
    );
  }
}

enum OrderStatus {
  placed('placed', 'Đã đặt hàng'),
  preparing('preparing', 'Đang chuẩn bị'),
  delivering('delivering', 'Đang giao hàng'),
  completed('completed', 'Hoàn thành'),
  cancelled('cancelled', 'Đã hủy');

  final String dbValue;
  final String displayLabel;
  const OrderStatus(this.dbValue, this.displayLabel);

  static OrderStatus fromDbValue(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => throw ArgumentError('Invalid OrderStatus: $value'),
    );
  }
}

enum PaymentMethod {
  cod('cod', 'Thanh toán khi nhận hàng (COD)'),
  online('online', 'Thanh toán trực tuyến');

  final String dbValue;
  final String displayLabel;
  const PaymentMethod(this.dbValue, this.displayLabel);

  static PaymentMethod fromDbValue(String value) {
    return PaymentMethod.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => throw ArgumentError('Invalid PaymentMethod: $value'),
    );
  }
}

enum PaymentStatus {
  unpaid('unpaid', 'Chưa thu tiền'),
  pending('pending', 'Chờ thanh toán'),
  paid('paid', 'Đã thanh toán'),
  failed('failed', 'Thanh toán thất bại'),
  expired('expired', 'Quá hạn thanh toán'),
  refundRequested('refund_requested', 'Đang chờ hoàn tiền'),
  refunded('refunded', 'Đã hoàn tiền'),
  refundFailed('refund_failed', 'Hoàn tiền thất bại');

  final String dbValue;
  final String displayLabel;
  const PaymentStatus(this.dbValue, this.displayLabel);

  static PaymentStatus fromDbValue(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => throw ArgumentError('Invalid PaymentStatus: $value'),
    );
  }
}

enum PaymentTxnType {
  payment('payment', 'Thanh toán'),
  refund('refund', 'Hoàn tiền');

  final String dbValue;
  final String displayLabel;
  const PaymentTxnType(this.dbValue, this.displayLabel);

  static PaymentTxnType fromDbValue(String value) {
    return PaymentTxnType.values.firstWhere(
      (e) => e.dbValue == value,
      orElse: () => throw ArgumentError('Invalid PaymentTxnType: $value'),
    );
  }
}
