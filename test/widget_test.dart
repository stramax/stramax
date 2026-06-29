import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fanta_ai/main.dart';

void main() {
  testWidgets('shows imported players and filters by role', (tester) async {
    await tester.pumpWidget(const FantaAI());
    await tester.pump();

    expect(find.text('Fantacalcio AI'), findsWidgets);
    expect(find.text('Malen'), findsOneWidget);

    await tester.tap(find.text('P'));
    await tester.pumpAndSettle();

    expect(find.text('Svilar'), findsOneWidget);
    expect(find.text('Malen'), findsNothing);
  });

  testWidgets('filters players by name search', (tester) async {
    await tester.pumpWidget(const FantaAI());
    await tester.pump();

    await tester.enterText(find.byType(EditableText), 'dimarco');
    await tester.pumpAndSettle();

    expect(find.text('Dimarco'), findsOneWidget);
    expect(find.text('Malen'), findsNothing);
  });
}
