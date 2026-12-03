// Basic smoke test for the ReadyTogether app shell.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:emergency_prep_app/core/theme/app_theme.dart';
import 'package:emergency_prep_app/features/onboarding/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding screen renders the first question', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: OnboardingScreen(onComplete: () {}),
        ),
      ),
    );

    expect(find.text('How many people live in your household?'), findsOneWidget);
  });
}
