import 'package:supabase_flutter/supabase_flutter.dart';

class EnvConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}

Future<void> initSupabase() async {
  if (!EnvConfig.isConfigured) {
    throw StateError(
      'Thiếu SUPABASE_URL hoặc SUPABASE_ANON_KEY. '
      'Hãy chạy ứng dụng kèm --dart-define-from-file=../../env.dev.json',
    );
  }

  await Supabase.initialize(
    url: EnvConfig.supabaseUrl,
    publishableKey: EnvConfig.supabaseAnonKey,
  );
}
