// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:get/get.dart';
import 'package:make_my_league/main.dart';

void main() {
  testWidgets('Shows login screen by default', (WidgetTester tester) async {
    setupDependencies();
    await tester.pumpWidget(const MyApp());

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('MakeMyLeague'), findsOneWidget);
    // Home screen content should not be visible before login
    expect(find.text('Welcome back'), findsNothing);
    Get.reset();
  });
}
