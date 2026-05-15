import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inteligent_baby_mobile/core/theme/app_theme.dart';
import 'package:inteligent_baby_mobile/widgets/app_button.dart';
import 'package:inteligent_baby_mobile/widgets/triage_chip.dart';

void main() {
  testWidgets('AppButton renders its label and responds to taps', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: AppButton(
              label: 'Send',
              onPressed: () => pressed++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Send'), findsOneWidget);
    await tester.tap(find.text('Send'));
    expect(pressed, 1);
  });

  testWidgets('TriageChip renders semantic labels per level', (tester) async {
    for (final entry in {
      'NORMAL': 'Normal',
      'CONSULT_DOCTOR': 'Consult',
      'URGENT': 'Urgent',
      'EMERGENCY': 'Emergency',
    }.entries) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: TriageChip(level: entry.key)),
        ),
      );
      expect(find.text(entry.value), findsOneWidget);
    }
  });
}
