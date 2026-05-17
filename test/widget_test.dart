import 'package:flutter_test/flutter_test.dart';

// Ensure this matches the name in your pubspec.yaml file
import 'package:mad_project/main.dart';

void main() {
  testWidgets('App loads and shows Dashboard smoke test', (
    WidgetTester tester,
  ) async {
    // 1. Build our app and trigger a frame.
    await tester.pumpWidget(const MadProjectApp());

    // 2. Because our MockHabitRepository has an artificial 800ms delay
    // to simulate a real database, we need to tell the tester to wait
    // until all animations and loading spinners are finished.
    await tester.pumpAndSettle();

    // 3. Verify that the Dashboard screen loaded correctly by looking for the title
    expect(find.text("Today's Habits"), findsOneWidget);
  });
}
