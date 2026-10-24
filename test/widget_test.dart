import 'package:flutter_test/flutter_test.dart';

import 'package:women_safety_flutter/main.dart';

void main() {
  testWidgets('Dashboard UI renders correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const WomenSafetyApp());

    // Verify that the SOS button is present
    expect(find.text('SOS'), findsOneWidget);

    // Verify that the Bottom Navigation Bar items exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
