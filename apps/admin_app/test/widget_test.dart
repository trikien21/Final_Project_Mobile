import 'package:admin_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';

void main() {
  testWidgets('renders admin app smoke test screen when unconfigured',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AdminApp(supabaseConfigured: false),
      ),
    );

    expect(find.text('Food Delivery — Admin'), findsOneWidget);
    expect(find.text('ADMIN'), findsOneWidget);
    expect(find.text('Chưa nạp cấu hình Supabase'), findsOneWidget);
  });
}
