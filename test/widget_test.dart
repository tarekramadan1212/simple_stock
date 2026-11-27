import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:simple_stock/core/di/injection_container.dart' as di;
import 'package:simple_stock/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    await di.init();
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SimpleStockApp());
    await tester.pumpAndSettle();

    expect(find.text('License Activation'), findsOneWidget);
  });
}
