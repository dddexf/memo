import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';

import 'package:memo_app/app/app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('creates and saves a note through the UI', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MemoApp()));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final titleField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Title',
    );
    final contentField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Write your note...',
    );

    await tester.enterText(titleField, 'Trip ideas');
    await tester.enterText(
      contentField,
      'Pack passport and offline maps',
    );
    await tester.pump(const Duration(milliseconds: 450));

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Trip ideas'), findsOneWidget);
  });
}
