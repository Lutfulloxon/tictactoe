// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:telegram/screen_lock_app.dart';

void main() {
  testWidgets('Screen Lock App test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(ScreenLockApp());

    // Verify that lock screen is shown
    expect(find.text('TELEFON QULFLANGAN'), findsOneWidget);
    expect(find.text('Parolni kiriting'), findsOneWidget);

    // Test number input
    await tester.tap(find.text('0'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.pump();
    await tester.tap(find.text('0'));
    await tester.pump();

    // Verify success dialog appears
    expect(find.text('Muvaffaqiyat!'), findsOneWidget);
  });
}
