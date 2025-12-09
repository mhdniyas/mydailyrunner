import 'package:flutter_test/flutter_test.dart';

import 'package:fintrack_app/main.dart';

void main() {
  testWidgets('Dashboard renders neon navigation', (tester) async {
    await tester.pumpWidget(const FinTrackApp());

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Reminders'), findsWidgets);
    expect(find.text('Reports'), findsWidgets);
  });
}
