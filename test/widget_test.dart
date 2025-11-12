import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart'; // ✅ import trực tiếp file lib/main.dart

void main() {
  testWidgets('App boots successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const HikeApp()); // hoặc const MyApp() nếu class tên MyApp
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
