import 'package:flutter/material.dart';
import 'package:shared_core/shared_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (EnvConfig.isConfigured) {
    await initSupabase();
  }
  runApp(const ProviderScope(child: CustomerApp()));
}

class CustomerApp extends StatelessWidget {
  final bool? supabaseConfigured;

  const CustomerApp({super.key, this.supabaseConfigured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Delivery — Customer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: RealtimeSmokeTestScreen(
        appTitle: 'Food Delivery — Customer',
        roleBadge: 'CUSTOMER',
        accentColor: Colors.deepOrange,
        supabaseConfigured: supabaseConfigured,
      ),
    );
  }
}
