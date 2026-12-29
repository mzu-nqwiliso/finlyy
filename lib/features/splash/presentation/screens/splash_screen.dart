import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionController = ref.watch(authSessionControllerProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.lightBackground,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.lightBackground,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.screenPadding,
            ),
            child: AnimatedBuilder(
              animation: sessionController,
              builder: (context, _) {
                final state = sessionController.state;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      AppAssets.finlyyLogo,
                      width: 100,
                      fit: BoxFit.contain,
                      semanticsLabel: 'FINLYY',
                    ),

                    if (state == AuthSessionState.error) ...[
                      const SizedBox(height: AppDimensions.spacing24),

                      Text(
                        sessionController.errorMessage ??
                            'Something went wrong. Please try again.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.lightTextPrimary,
                        ),
                      ),

                      const SizedBox(height: AppDimensions.spacing16),

                      AppButton(
                        label: 'Try again',
                        fullWidth: false,
                        size: AppButtonSize.sm,
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        onPressed: sessionController.retry,
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
