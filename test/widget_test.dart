import 'package:flutter_test/flutter_test.dart';
import 'package:dynamic_app_icon/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Dynamic App Icon'), findsOneWidget);
    expect(find.text('Select an App Icon'), findsOneWidget);
  });
}