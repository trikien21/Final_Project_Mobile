-- =============================================================================
-- Giai đoạn 1 — Khởi tạo cấu trúc CSDL nền tảng (11 bảng, Index, Seed, Realtime)
-- Topic 6: Online Food Order and Delivery Tracking Application (R1–R12)
-- Lưu ý:
--   - Script viết theo kiểu idempotent (chạy lại nhiều lần không lỗi).
--   - Các chính sách phân quyền RLS, Auth Trigger ép role='customer' và các hàm
--     RPC nghiệp vụ sẽ được bổ sung từ Giai đoạn 2 (002_rls_auth.sql trở đi).
-- =============================================================================

create extension if not exists pgcrypto;

-- -----------------------------------------------------------------------------
-- Hàm trigger tự động cập nhật cột updated_at
-- -----------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- -----------------------------------------------------------------------------
-- 1. profiles (R2, R6, R7): Hồ sơ người dùng gắn với auth.users
-- -----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text not null,
  phone text,
  default_address text,
  role text not null default 'customer'
    check (role in ('admin', 'customer', 'shipper')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 2. menus (R1): Danh mục thực đơn
-- -----------------------------------------------------------------------------
create table if not exists public.menus (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  display_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 3. food_items (R1): Món ăn (giá lưu số nguyên VNĐ, không xóa cứng)
-- -----------------------------------------------------------------------------
create table if not exists public.food_items (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  image_url text,
  price integer not null check (price >= 0),
  is_available boolean not null default true,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 4. menu_items (R1): Bảng liên kết N-N giữa thực đơn và món ăn
-- -----------------------------------------------------------------------------
create table if not exists public.menu_items (
  menu_id uuid not null references public.menus(id) on delete cascade,
  food_item_id uuid not null references public.food_items(id) on delete cascade,
  display_order integer not null default 0,
  primary key (menu_id, food_item_id)
);

-- -----------------------------------------------------------------------------
-- 5. cart_items (R8): Giỏ hàng độc lập của từng khách hàng
-- -----------------------------------------------------------------------------
create table if not exists public.cart_items (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete cascade,
  food_item_id uuid not null references public.food_items(id) on delete cascade,
  quantity integer not null check (quantity between 1 and 99),
  updated_at timestamptz not null default now(),
  unique (customer_id, food_item_id)
);

-- -----------------------------------------------------------------------------
-- 6. favorites (R12): Danh sách món yêu thích của từng khách hàng
-- -----------------------------------------------------------------------------
create table if not exists public.favorites (
  customer_id uuid not null references public.profiles(id) on delete cascade,
  food_item_id uuid not null references public.food_items(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (customer_id, food_item_id)
);

-- -----------------------------------------------------------------------------
-- 7. app_settings (R10): Cấu hình hệ thống (mặc định phí giao hàng = 15.000đ)
-- -----------------------------------------------------------------------------
create table if not exists public.app_settings (
  key text primary key,
  value_int integer not null check (value_int >= 0),
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 8. orders (R3, R4, R5, R9, R10, R11): Đơn hàng & dữ liệu snapshot
-- -----------------------------------------------------------------------------
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_code text not null unique,
  customer_id uuid not null references public.profiles(id),
  shipper_id uuid references public.profiles(id),
  order_status text not null
    check (order_status in ('placed', 'preparing', 'delivering', 'completed', 'cancelled')),
  payment_method text not null
    check (payment_method in ('cod', 'online')),
  payment_status text not null
    check (payment_status in (
      'unpaid', 'pending', 'paid', 'failed', 'expired',
      'refund_requested', 'refunded', 'refund_failed'
    )),
  subtotal_amount integer not null check (subtotal_amount >= 0),
  delivery_fee integer not null check (delivery_fee >= 0),
  total_amount integer not null check (total_amount = subtotal_amount + delivery_fee),
  customer_name_snapshot text not null,
  customer_phone_snapshot text not null,
  delivery_address_snapshot text not null,
  note text,
  idempotency_key uuid not null unique,
  payment_expires_at timestamptz,
  cancel_reason text,
  cancelled_by uuid references public.profiles(id),
  cancelled_role text
    check (cancelled_role is null or cancelled_role in ('admin', 'customer', 'system')),
  previous_status text
    check (previous_status is null or previous_status in ('placed', 'preparing')),
  cancelled_at timestamptz,
  preparing_at timestamptz,
  assigned_at timestamptz,
  assigned_by uuid references public.profiles(id),
  picked_up_at timestamptz,
  delivered_at timestamptz,
  paid_at timestamptz,
  version integer not null default 1 check (version >= 1),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 9. order_items (R3): Chi tiết món ăn snapshot tại thời điểm đặt đơn
-- -----------------------------------------------------------------------------
create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  food_item_id uuid not null references public.food_items(id),
  food_name_snapshot text not null,
  unit_price_snapshot integer not null check (unit_price_snapshot >= 0),
  quantity integer not null check (quantity >= 1),
  line_total integer not null check (line_total = unit_price_snapshot * quantity)
);

-- -----------------------------------------------------------------------------
-- 10. payment_transactions (R9, R11): Lịch sử giao dịch thanh toán & hoàn tiền
--     Lưu ý bảo mật: không bao giờ lưu số thẻ/CVV vào raw_payload.
-- -----------------------------------------------------------------------------
create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  txn_type text not null check (txn_type in ('payment', 'refund')),
  method text not null check (method in ('cod', 'online')),
  provider text not null,
  txn_ref text not null unique,
  gateway_txn_id text unique,
  amount integer not null check (amount >= 0),
  status text not null check (status in (
    'pending', 'paid', 'failed', 'expired',
    'refund_requested', 'refunded', 'refund_failed'
  )),
  raw_payload jsonb,
  actor_id uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 11. order_status_logs (R4, R11): Nhật ký chuyển trạng thái đơn hàng
-- -----------------------------------------------------------------------------
create table if not exists public.order_status_logs (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  from_status text,
  to_status text not null,
  actor_id uuid references public.profiles(id),
  actor_role text not null check (actor_role in ('admin', 'customer', 'shipper', 'system')),
  note text,
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- Triggers tự động cập nhật updated_at
-- -----------------------------------------------------------------------------
drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists trg_menus_updated_at on public.menus;
create trigger trg_menus_updated_at
  before update on public.menus
  for each row execute function public.set_updated_at();

drop trigger if exists trg_food_items_updated_at on public.food_items;
create trigger trg_food_items_updated_at
  before update on public.food_items
  for each row execute function public.set_updated_at();

drop trigger if exists trg_cart_items_updated_at on public.cart_items;
create trigger trg_cart_items_updated_at
  before update on public.cart_items
  for each row execute function public.set_updated_at();

drop trigger if exists trg_app_settings_updated_at on public.app_settings;
create trigger trg_app_settings_updated_at
  before update on public.app_settings
  for each row execute function public.set_updated_at();

drop trigger if exists trg_orders_updated_at on public.orders;
create trigger trg_orders_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

drop trigger if exists trg_payment_transactions_updated_at on public.payment_transactions;
create trigger trg_payment_transactions_updated_at
  before update on public.payment_transactions
  for each row execute function public.set_updated_at();

-- -----------------------------------------------------------------------------
-- Chỉ mục (Indexes) tối ưu truy vấn & bảo vệ toàn vẹn
-- -----------------------------------------------------------------------------
create index if not exists idx_profiles_role on public.profiles (role);
create index if not exists idx_profiles_phone on public.profiles (phone);

create index if not exists idx_menus_active_order on public.menus (is_active, display_order);
create index if not exists idx_food_items_active_available on public.food_items (is_active, is_available);

create index if not exists idx_cart_items_customer on public.cart_items (customer_id);

-- Chỉ mục trọng tâm cho R5 (tra cứu lịch sử theo khách / shipper / ngày)
create index if not exists idx_orders_customer_created
  on public.orders (customer_id, created_at desc);
create index if not exists idx_orders_shipper_created
  on public.orders (shipper_id, created_at desc);
create index if not exists idx_orders_created
  on public.orders (created_at desc);
create index if not exists idx_orders_status_created
  on public.orders (order_status, created_at desc);

create index if not exists idx_order_items_order
  on public.order_items (order_id);

create index if not exists idx_payment_txn_order_created
  on public.payment_transactions (order_id, created_at desc);

-- Partial Unique Index: chặn hoàn tiền thành công 2 lần cho cùng 1 đơn (R9, R11)
create unique index if not exists uq_payment_txn_refund_once
  on public.payment_transactions (order_id)
  where txn_type = 'refund' and status = 'refunded';

create index if not exists idx_order_status_logs_order_created
  on public.order_status_logs (order_id, created_at asc);

-- -----------------------------------------------------------------------------
-- Dữ liệu cấu hình ban đầu (R10)
-- -----------------------------------------------------------------------------
insert into public.app_settings (key, value_int)
values ('delivery_fee', 15000)
on conflict (key) do nothing;

-- -----------------------------------------------------------------------------
-- Bật Supabase Realtime cho các bảng cần đồng bộ tức thì (idempotent)
-- -----------------------------------------------------------------------------
do $$
declare
  tbl text;
  realtime_tables text[] := array[
    'app_settings',
    'food_items',
    'menus',
    'orders',
    'profiles'
  ];
begin
  foreach tbl in array realtime_tables loop
    begin
      execute format('alter publication supabase_realtime add table public.%I', tbl);
    exception
      when duplicate_object then
        null;
    end;
  end loop;
end $$;
