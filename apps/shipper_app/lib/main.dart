import 'package:flutter/material.dart';
import 'package:shared_core/shared_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (EnvConfig.isConfigured) {
    await initSupabase();
  }
  runApp(const ProviderScope(child: ShipperApp()));
}

class ShipperApp extends StatelessWidget {
  final bool? supabaseConfigured;

  const ShipperApp({super.key, this.supabaseConfigured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery — Shipper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: RealtimeSmokeTestScreen(
        appTitle: 'Food Delivery — Shipper',
        roleBadge: 'SHIPPER',
        accentColor: Colors.teal,
        supabaseConfigured: supabaseConfigured,
      ),
    );
  }
}
