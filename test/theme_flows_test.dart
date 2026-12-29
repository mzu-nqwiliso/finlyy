import 'dart:async';

import 'package:finly/app/app.dart';
import 'package:finly/app/theme/app_theme.dart';
import 'package:finly/core/widgets/app_scaffold.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/domain/entities/auth_user.dart';
import 'package:finly/features/authentication/domain/repositories/auth_repository.dart';
import 'package:finly/features/authentication/domain/results/auth_result.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/screens/phone_number_screen.dart';
import 'package:finly/features/profile/domain/entities/profile.dart';
import 'package:finly/features/profile/domain/repositories/profile_repository.dart';
import 'package:finly/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Auth extends Mock implements AuthRepository {}

class _Profiles extends Mock implements ProfileRepository {}

void main() {
  const user = AuthUser(id: 'test');
  const email = 'user@example.com';
  late _Auth auth;
  late _Profiles profiles;

  setUp(() {
    auth = _Auth();
    profiles = _Profiles();
    when(auth.restoreSession).thenAnswer((_) async => null);
    when(() => auth.authStateChanges).thenAnswer((_) => const Stream.empty());
  });

  Future<void> start(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          profileRepositoryProvider.overrideWithValue(profiles),
        ],
        child: const FinalyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'sign-in uses light inputs and preserves validation and loading',
    (tester) async {
      final result = Completer<AuthUser>();
      when(
        () => auth.signInWithPassword(email: email, password: 'test-password'),
      ).thenAnswer((_) => result.future);
      await start(tester);
      await tap(tester, 'Sign in');
      final fields = find.byType(TextField);
      final colors = AppTheme.light.colorScheme;
      for (final field in tester.widgetList<TextField>(fields)) {
        expect(field.style?.color, colors.onSurface);
      }
      expect(
        tester
            .widget<AppButton>(
              find.widgetWithText(AppButton, 'Continue with Apple'),
            )
            .enabled,
        isFalse,
      );
      await tap(tester, 'Sign in');
      expect(
        tester
            .widget<Text>(find.text('Enter your email address.'))
            .style
            ?.color,
        colors.error,
      );
      await tester.enterText(fields.first, email);
      await tester.pump();
      await tester.tap(find.byTooltip('Clear'));
      await tester.pump();
      expect(tester.widget<TextField>(fields.first).controller!.text, isEmpty);
      await tester.enterText(fields.first, email);
      await tester.enterText(fields.last, 'test-password');
      await tap(tester, 'Show');
      expect(tester.widget<TextField>(fields.last).obscureText, isFalse);
      await tap(tester, 'Hide');
      expect(tester.widget<TextField>(fields.last).obscureText, isTrue);
      await tester.tap(find.text('Sign in'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      result.completeError(
        const PasswordSignInException(
          type: PasswordSignInFailureType.invalidCredentials,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Your email or password is incorrect.'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  testWidgets('sign-in and logout respond to session changes', (tester) async {
    final sessions = StreamController<AuthUser?>();
    addTearDown(sessions.close);
    when(() => auth.authStateChanges).thenAnswer((_) => sessions.stream);
    when(
      () => auth.signInWithPassword(email: email, password: 'test-password'),
    ).thenAnswer((_) async {
      sessions.add(user);
      return user;
    });
    when(profiles.getCurrentProfile).thenAnswer(
      (_) async => Profile(
        id: user.id,
        username: 'demo',
        preferredCurrency: 'ZAR',
        onboardingCompleted: true,
      ),
    );
    when(auth.signOut).thenAnswer((_) async => sessions.add(null));
    await start(tester);
    await tap(tester, 'Sign in');
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, email);
    await tester.enterText(fields.last, 'test-password');
    await tap(tester, 'Sign in');
    await tap(tester, 'Log out');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Log out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign up with email'), findsOneWidget);
    verify(auth.signOut).called(1);
  });

  testWidgets(
    'registration validates email and passes six digits to verification',
    (tester) async {
      when(() => auth.requestEmailOtp(email)).thenAnswer((_) async {});
      when(() => auth.verifyEmailOtp(email: email, code: '123456')).thenThrow(
        const EmailOtpException(type: EmailOtpFailureType.invalidCode),
      );
      await start(tester);
      await tap(tester, 'Sign up with email');
      final field = find.byType(TextField);
      await tester.enterText(field, 'invalid');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Please enter a valid email address.'), findsOneWidget);
      await tester.enterText(field, email);
      await tester.pump();
      await tap(tester, 'Continue');
      expect(find.text('Please enter the code'), findsOneWidget);
      await tester.enterText(field, '123456');
      await tester.pump();
      expect(tester.widget<TextField>(field).controller!.text, '123-456');
      await tap(tester, 'Confirm code');
      expect(
        find.text('The verification code is incorrect or has expired.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextField>(field)
            .decoration!
            .enabledBorder!
            .borderSide
            .color,
        AppTheme.light.colorScheme.error,
      );
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Email address'), findsOneWidget);
    },
  );

  testWidgets(
    'restored profile follows setup through home and logout confirmation',
    (tester) async {
      String? username;
      String? currency;
      var completed = false;
      when(auth.restoreSession).thenAnswer((_) async => user);
      when(profiles.getCurrentProfile).thenAnswer(
        (_) async => Profile(
          id: user.id,
          username: username,
          preferredCurrency: currency,
          onboardingCompleted: completed,
        ),
      );
      when(
        () => profiles.isUsernameAvailable('demo'),
      ).thenAnswer((_) async => true);
      when(() => profiles.saveUsername('demo')).thenAnswer((_) async {
        username = 'demo';
      });
      when(() => profiles.saveCurrency('ZAR')).thenAnswer((_) async {
        currency = 'ZAR';
      });
      when(profiles.completeOnboarding).thenAnswer((_) async {
        completed = true;
      });
      await start(tester);
      expect(find.text('Choose a username'), findsOneWidget);
      final field = find.byType(TextField);
      await tester.enterText(field, 'demo');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      await tap(tester, 'Continue');
      expect(find.text('Select Currency'), findsOneWidget);
      await tester.enterText(field, 'zar');
      await tester.pumpAndSettle();
      await tap(tester, 'ZAR');
      expect(find.text('Get notified'), findsOneWidget);
      await tap(tester, 'Later');
      await tap(tester, 'Log out');
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).backgroundColor,
        AppTheme.light.colorScheme.surface,
      );
      await tap(tester, 'Cancel');
      verifyNever(auth.signOut);
      expect(find.text('Log out'), findsOneWidget);
    },
  );

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets(
      'background and system icons follow ${theme.brightness.name} theme',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const AppScaffold(body: SizedBox.expand()),
          ),
        );
        final dark = theme.brightness == Brightness.dark;
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        );
        final icons = dark ? Brightness.light : Brightness.dark;
        expect(region.value.statusBarIconBrightness, icons);
        expect(region.value.systemNavigationBarIconBrightness, icons);
        expect(
          region.value.systemNavigationBarColor,
          theme.scaffoldBackgroundColor,
        );
        if (!dark) {
          expect(theme.scaffoldBackgroundColor, Colors.white);
        }
        expect(
          find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).image != null,
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'country picker and search follow ${theme.brightness.name} theme',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: PhoneNumberScreen(onBack: () {}, onContinue: (_) async {}),
          ),
        );
        final field = find.byType(TextField);
        expect(
          tester.widget<TextField>(field).decoration!.fillColor,
          theme.colorScheme.surface,
        );
        await tap(tester, '+27');
        expect(
          tester
              .widget<TextField>(field)
              .decoration!
              .focusedBorder!
              .borderSide
              .color,
          theme.colorScheme.onSurfaceVariant,
        );
        await tester.enterText(field, 'nonexistent');
        await tester.pumpAndSettle();
        expect(find.text('No countries found'), findsOneWidget);
        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();
        await tester.enterText(field, 'keny');
        await tester.pumpAndSettle();
        await tap(tester, 'Kenya');
        expect(find.text('+254'), findsOneWidget);
      },
    );
  }
}
