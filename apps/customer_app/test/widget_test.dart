import 'package:customer_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';

void main() {
  testWidgets('renders customer app smoke test screen when unconfigured',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: CustomerApp(supabaseConfigured: false),
      ),
    );

    expect(find.text('Food Delivery — Customer'), findsOneWidget);
    expect(find.text('CUSTOMER'), findsOneWidget);
    expect(find.text('Chưa nạp cấu hình Supabase'), findsOneWidget);
  });
}
