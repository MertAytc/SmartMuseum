import 'package:flutter_test/flutter_test.dart';

import 'package:smartmuseum/main.dart';

void main() {
  testWidgets('SmartMuseum app loads and shows home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SmartMuseumApp());

    expect(find.text('SmartMuseum'), findsOneWidget);
    expect(find.text('Müzeyi kendi ritminde keşfet'), findsOneWidget);
    expect(find.byIcon(Icons.radar), findsOneWidget);
  });
}
