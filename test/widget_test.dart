// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test_demo/main.dart';

void main() {
  testWidgets('Task creation updates shared list', (tester) async {
    await tester.pumpWidget(const TaskSharingApp());

    expect(
      find.text('Share the first task to start collaborating in real time.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byType(TextField),
      'Draft integration plan',
    );
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('Draft integration plan'), findsOneWidget);
  });
}
