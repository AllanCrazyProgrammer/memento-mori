import 'package:flutter_test/flutter_test.dart';
import 'package:memento_mori/main.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MementoMoriApp(showOnboarding: false));
    expect(find.text('MEMENTO MORI'), findsOneWidget);
  });
}
