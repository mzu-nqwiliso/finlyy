import 'dart:async';

import 'package:finly/app/theme/app_theme.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/presentation/controllers/auth_screen_controller.dart';
import 'package:finly/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('onboarding renders in ${theme.brightness.name} mode', (
      tester,
    ) async {
      final signIn = Completer<void>();
      final controller = AuthScreenController(
        onGoogleSignUp: () => signIn.future,
      );
      addTearDown(controller.dispose);
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: theme,
            home: OnboardingScreen(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final asset = AssetImage(
        theme.brightness == Brightness.light
            ? AppAssets.lightBg
            : AppAssets.darkBg,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).image?.image == asset,
        ),
        findsOneWidget,
      );

      final buttons = tester.widgetList<AppButton>(find.byType(AppButton));
      expect(
        {for (final button in buttons) button.label: button.variant},
        {
          'Sign in': AppButtonVariant.text,
          'Continue with Google': AppButtonVariant.outlined,
          'Continue with Apple': AppButtonVariant.outlined,
          'Sign up with email': AppButtonVariant.primary,
        },
      );

      final emailButton = find.widgetWithText(AppButton, 'Sign up with email');
      final background = find.descendant(
        of: emailButton,
        matching: find.byType(Ink),
      );
      final decoration =
          tester.widget<Ink>(background).decoration as BoxDecoration;
      expect(decoration.gradient, isA<LinearGradient>());
      expect(tester.getSize(background), tester.getSize(emailButton));

      final pending = controller.run(AuthMethod.google);
      await tester.pump();
      expect(background, findsNothing);

      signIn.complete();
      await pending;
      await tester.pumpAndSettle();
      expect(background, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
