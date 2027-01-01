import 'package:flutter/material.dart';
import 'package:shared_core/shared_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (EnvConfig.isConfigured) {
    await initSupabase();
  }
  runApp(const ProviderScope(child: AdminApp()));
}

class AdminApp extends StatelessWidget {
  final bool? supabaseConfigured;

  const AdminApp({super.key, this.supabaseConfigured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery — Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: RealtimeSmokeTestScreen(
        appTitle: 'Food Delivery — Admin',
        roleBadge: 'ADMIN',
        accentColor: Colors.indigo,
        supabaseConfigured: supabaseConfigured,
      ),
    );
  }
}
