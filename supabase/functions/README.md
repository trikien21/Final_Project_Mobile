# Supabase Edge Functions

Thư mục này chứa các hàm máy chủ (Edge Functions) chạy trên Supabase:

- **Giai đoạn 1**: `sandbox-ping` — kiểm tra sớm khóa Sandbox thanh toán (VNPay/MoMo) và tạo URL thanh toán ký số thử nghiệm.
- **Giai đoạn 2**: `admin-create-shipper` — cho phép Admin tạo tài khoản Shipper an toàn bằng quyền máy chủ.
- **Giai đoạn 6**: `payment-create-url`, `payment-ipn`, `payment-query-status`, `payment-refund` — xử lý thanh toán trực tuyến và hoàn tiền qua cổng Sandbox.

> **Lưu ý bảo mật**: Không bao giờ lưu khóa bí mật (`service_role_key`, `VNP_HASH_SECRET`, `MOMO_SECRET_KEY`) trong mã nguồn hoặc đẩy lên Git. Chỉ đặt bằng `supabase secrets set`.
