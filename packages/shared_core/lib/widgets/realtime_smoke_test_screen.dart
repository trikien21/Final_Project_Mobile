import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_config.dart';
import '../utils/vnd_formatter.dart';

class RealtimeSmokeTestScreen extends StatefulWidget {
  final String appTitle;
  final String roleBadge;
  final Color accentColor;
  final bool? supabaseConfigured;

  const RealtimeSmokeTestScreen({
    super.key,
    required this.appTitle,
    required this.roleBadge,
    required this.accentColor,
    this.supabaseConfigured,
  });

  @override
  State<RealtimeSmokeTestScreen> createState() =>
      _RealtimeSmokeTestScreenState();
}

class _RealtimeSmokeTestScreenState extends State<RealtimeSmokeTestScreen> {
  Stream<List<Map<String, dynamic>>>? _deliveryFeeStream;

  bool get _isConfigured => widget.supabaseConfigured ?? EnvConfig.isConfigured;

  @override
  void initState() {
    super.initState();
    if (_isConfigured) {
      _deliveryFeeStream = Supabase.instance.client
          .from('app_settings')
          .stream(primaryKey: ['key'])
          .eq('key', 'delivery_fee');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.accentColor,
        foregroundColor: Colors.white,
        title: Text(widget.appTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text(
                widget.roleBadge,
                style: TextStyle(
                  color: widget.accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              backgroundColor: Colors.white,
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: !_isConfigured
                ? _buildMissingConfigCard(theme)
                : _buildRealtimeCard(theme),
          ),
        ),
      ),
    );
  }

  Widget _buildMissingConfigCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange[800]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chưa nạp cấu hình Supabase',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Hãy chạy ứng dụng kèm tệp env.dev.json để kết nối dự án Supabase:',
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const SelectableText(
                'flutter run --dart-define-from-file=../../env.dev.json',
                style: TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRealtimeCard(ThemeData theme) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _deliveryFeeStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang kết nối Supabase Realtime...'),
                ],
              );
            }

            if (snapshot.hasError) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Chưa đọc được bảng app_settings',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kiểm tra xem bạn đã chạy tệp supabase/migrations/001_init_schema.sql '
                    'trong Supabase SQL Editor chưa.',
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    'Chi tiết lỗi: ${snapshot.error}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.red[700],
                    ),
                  ),
                ],
              );
            }

            final rows = snapshot.data ?? const [];
            if (rows.isEmpty) {
              return const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, color: Colors.orange, size: 36),
                  SizedBox(height: 12),
                  Text(
                    'Không tìm thấy dòng delivery_fee trong bảng app_settings.',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }

            final feeValue = rows.first['value_int'] as int? ?? 0;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sync, color: widget.accentColor, size: 40),
                const SizedBox(height: 12),
                Text(
                  'Thử nghiệm Realtime — Giai đoạn 1',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  'Phí giao hàng hiện tại',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  VndFormatter.format(feeValue),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: widget.accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  'Hãy mở Supabase Table Editor → bảng app_settings → sửa value_int '
                  'của delivery_fee (ví dụ 20000) và lưu lại. '
                  'Số tiền phía trên sẽ tự đổi trong 1–3 giây mà không cần tải lại.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
