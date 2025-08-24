// Tic Tac Toe o'yini uchun testlar

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tictac/main.dart';

void main() {
  testWidgets('Tic Tac Toe o\'yini ishga tushadi', (WidgetTester tester) async {
    // Ilovani ishga tushirish
    await tester.pumpWidget(const TicTacToeApp());

    // AppBar mavjudligini tekshirish
    expect(find.text('Tic Tac Toe'), findsOneWidget);

    // Boshlang'ich holat - X o'yinchining navbati
    expect(find.text('X o\'yinchining navbati'), findsOneWidget);

    // 9 ta katakcha mavjudligini tekshirish
    expect(find.byType(GestureDetector), findsNWidgets(9));

    // Yangi o'yin tugmasi mavjudligini tekshirish
    expect(find.text('Yangi o\'yin'), findsOneWidget);
  });

  testWidgets('O\'yin logikasi ishlaydi', (WidgetTester tester) async {
    await tester.pumpWidget(const TicTacToeApp());

    // Birinchi katakchani bosish
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();

    // X belgisi paydo bo'lganini tekshirish
    expect(find.text('X'), findsOneWidget);

    // O o'yinchining navbati bo'lganini tekshirish
    expect(find.text('O o\'yinchining navbati'), findsOneWidget);
  });

  testWidgets('Yangi o\'yin tugmasi ishlaydi', (WidgetTester tester) async {
    await tester.pumpWidget(const TicTacToeApp());

    // Birinchi katakchani bosish
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();

    // Yangi o'yin tugmasini bosish
    await tester.tap(find.text('Yangi o\'yin'));
    await tester.pump();

    // Maydon tozalanganini va X o'yinchining navbati bo'lganini tekshirish
    expect(find.text('X'), findsNothing);
    expect(find.text('X o\'yinchining navbati'), findsOneWidget);
  });
}
