import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_web_ocr_app/main.dart';

void main() {
  testWidgets('App loads with OCR title', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    expect(find.text('Flutter Web OCR'), findsOneWidget);
  });

  testWidgets('Button to extract text is visible', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    expect(find.text('Select Image & Extract Text'), findsOneWidget);
  });
}
