import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';
import 'package:shipper_app/main.dart';

void main() {
  testWidgets('renders shipper app smoke test screen when unconfigured',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: ShipperApp(supabaseConfigured: false),
      ),
    );

    expect(find.text('Food Delivery — Shipper'), findsOneWidget);
    expect(find.text('SHIPPER'), findsOneWidget);
    expect(find.text('Chưa nạp cấu hình Supabase'), findsOneWidget);
  });
}
