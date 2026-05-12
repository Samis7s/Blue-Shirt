import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:for_test/main.dart';

void main() {
  testWidgets('shows the home navigation shell', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('حسابي'), findsOneWidget);
    expect(find.text('المتجر'), findsOneWidget);
    expect(find.text('البث المباشر'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });
}
