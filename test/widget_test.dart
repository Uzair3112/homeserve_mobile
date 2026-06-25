import 'package:flutter_test/flutter_test.dart';
import 'package:homeserve_mobile/app/app.dart';

void main() {
  testWidgets('App renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const HomeServeApp());
    await tester.pump();
    expect(find.text('HomeServe'), findsOneWidget);
  });
}
