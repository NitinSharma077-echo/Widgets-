import 'package:flutter_test/flutter_test.dart';
import 'package:widgets/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DeviceWidgetsApp());
    expect(find.byType(DeviceWidgetsApp), findsOneWidget);
  });
}
