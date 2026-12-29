import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/core/widgets/app_scaffold.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RouteErrorScreen extends StatelessWidget {
  const RouteErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AppScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline_rounded, size: 56, color: colors.error),
              const SizedBox(height: AppDimensions.spacing24),
              Text(
                'We hit a snag',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: AppDimensions.spacing8),
              Text(
                'This page could not be opened. You can return to onboarding or go straight to sign in.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppDimensions.spacing32),
              AppButton(
                label: 'Back to onboarding',
                onPressed: () => context.goNamed(RouteNames.onboardingScreen),
              ),
              const SizedBox(height: AppDimensions.spacing12),
              AppButton(
                label: 'Go to sign in',
                variant: AppButtonVariant.text,
                fullWidth: false,
                size: AppButtonSize.sm,
                onPressed: () => context.goNamed(RouteNames.onboardingScreen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
