import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/utils/email_utils.dart';
import 'package:finly/core/widgets/app_scaffold.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/core/widgets/buttons/app_text_button.dart';
import 'package:finly/core/widgets/inputs/app_password_field.dart';
import 'package:finly/core/widgets/inputs/app_text_field.dart';
import 'package:finly/features/authentication/domain/results/auth_result.dart';
import 'package:finly/features/authentication/presentation/controllers/auth_screen_controller.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.onForgotPassword});

  final VoidCallback? onForgotPassword;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  late final AuthScreenController _socialAuthController;

  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();

    _socialAuthController = AuthScreenController(
      repository: ref.read(authRepositoryProvider),
    );
    _socialAuthController.addListener(_handleSocialAuthResult);
  }

  void _handleSocialAuthResult() {
    if (!mounted) return;

    final result = _socialAuthController.consumeResult();

    switch (result) {
      case AuthSuccess():
        break;

      case AuthFailure(:final type):
        final message = switch (type) {
          AuthFailureType.network =>
            'Check your internet connection and try again.',
          AuthFailureType.configuration =>
            'Google sign in is currently unavailable.',
          AuthFailureType.invalidCredentials =>
            'Unable to verify your Google account.',
          AuthFailureType.sessionUnavailable =>
            'Unable to establish a secure session.',
          AuthFailureType.providerUnavailable =>
            'Google sign in failed. Please try again.',
          AuthFailureType.unknown => 'Something went wrong. Please try again.',
        };

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));

      case AuthCancelled():
      case null:
        break;
    }
  }

  void _onBackPressed() {
    final controller = ref.read(passwordSignInControllerProvider);

    if (controller.isLoading || _socialAuthController.isLoading) return;

    FocusScope.of(context).unfocus();

    if (context.canPop()) {
      context.pop();
      return;
    }

    context.goNamed(RouteNames.onboardingScreen);
  }

  void _onEmailChanged(String value) {
    final controller = ref.read(passwordSignInControllerProvider);

    if (_emailError != null) {
      setState(() {
        _emailError = null;
      });
    } else {
      setState(() {});
    }

    controller.clearError();
  }

  void _onPasswordChanged(String value) {
    final controller = ref.read(passwordSignInControllerProvider);

    if (_passwordError != null) {
      setState(() {
        _passwordError = null;
      });
    } else {
      setState(() {});
    }

    controller.clearError();
  }

  bool _validateForm() {
    final emailValue = _emailController.text.trim();
    final passwordValue = _passwordController.text;

    String? emailError;
    String? passwordError;

    if (emailValue.isEmpty) {
      emailError = 'Enter your email address.';
    } else if (!EmailUtils.isValid(emailValue)) {
      emailError = 'Enter a valid email address.';
    }

    if (passwordValue.isEmpty) {
      passwordError = 'Enter your password.';
    }

    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });

    if (emailError != null) {
      _emailFocusNode.requestFocus();
      return false;
    }

    if (passwordError != null) {
      _passwordFocusNode.requestFocus();
      return false;
    }

    return true;
  }

  Future<void> _onSignInPressed() async {
    final controller = ref.read(passwordSignInControllerProvider);

    if (controller.isLoading ||
        _socialAuthController.isLoading ||
        !_validateForm()) {
      return;
    }

    final email = EmailUtils.normalize(_emailController.text);

    if (email == null) {
      setState(() {
        _emailError = 'Enter a valid email address.';
      });

      _emailFocusNode.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();

    final signedIn = await controller.signIn(
      email: email,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (signedIn) {
      TextInput.finishAutofillContext();
    }
  }

  void _onForgotPasswordPressed() {
    final controller = ref.read(passwordSignInControllerProvider);

    if (controller.isLoading || _socialAuthController.isLoading) return;

    FocusScope.of(context).unfocus();

    final action = widget.onForgotPassword;

    if (action != null) {
      action();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password recovery will be added next.')),
    );
  }

  Widget _buildForm() {
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            label: 'Email',
            placeholder: 'Enter your email address',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.username, AutofillHints.email],
            errorText: _emailError,
            showClearButton: true,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: _onEmailChanged,
            onSubmitted: (_) {
              _passwordFocusNode.requestFocus();
            },
          ),

          const SizedBox(height: AppDimensions.spacing12),

          AppPasswordField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            label: 'Password',
            placeholder: 'Enter your password',
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            errorText: _passwordError,
            onChanged: _onPasswordChanged,
            onSubmitted: (_) {
              _onSignInPressed();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAuthenticationError(String message) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.spacing12),
      child: Text(
        message,
        style: textTheme.bodySmall?.copyWith(color: colors.error, height: 1.4),
      ),
    );
  }

  Widget _buildFooter({required bool isPasswordLoading, required bool isBusy}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      children: [
        AppButton(
          label: 'Sign in',
          enabled: !isBusy,
          isLoading: isPasswordLoading,
          onPressed: _onSignInPressed,
        ),

        const SizedBox(height: AppDimensions.spacing8),

        AppTextButton(
          label: 'Forgot password?',
          enabled: !isBusy,
          fullWidth: true,
          onPressed: _onForgotPasswordPressed,
        ),

        const SizedBox(height: AppDimensions.spacing8),
        Row(
          children: [
            Expanded(child: Divider(color: colors.outline, height: 1)),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing12,
              ),
              child: Text('or', style: textTheme.bodySmall),
            ),

            Expanded(child: Divider(color: colors.outline, height: 1)),
          ],
        ),

        const SizedBox(height: AppDimensions.spacing16),

        AppButton(
          label: 'Continue with Google',
          variant: AppButtonVariant.outlined,
          leading: SvgPicture.asset(
            AppAssets.googleLogo,
            width: 22,
            height: 22,
            excludeFromSemantics: true,
          ),
          enabled: !isBusy,
          isLoading: _socialAuthController.activeMethod == AuthMethod.google,
          onPressed: () => _socialAuthController.run(AuthMethod.google),
        ),

        const SizedBox(height: AppDimensions.spacing12),

        AppButton(
          label: 'Continue with Apple',
          variant: AppButtonVariant.outlined,
          leading: SvgPicture.asset(
            AppAssets.appleIcon,
            width: 22,
            height: 22,
            excludeFromSemantics: true,
            colorFilter: ColorFilter.mode(colors.onSurface, BlendMode.srcIn),
          ),
          enabled: false,
          onPressed: null,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _socialAuthController.removeListener(_handleSocialAuthResult);
    _socialAuthController.dispose();

    _emailController.dispose();
    _passwordController.dispose();

    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final controller = ref.watch(passwordSignInControllerProvider);

    return AnimatedBuilder(
      animation: Listenable.merge([controller, _socialAuthController]),
      builder: (context, _) {
        final authenticationError = controller.errorMessage;
        final isBusy = controller.isLoading || _socialAuthController.isLoading;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _onBackPressed();
            }
          },
          child: AppScaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: isBusy ? null : _onBackPressed,
                    icon: const Icon(Icons.arrow_back),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),

                  Expanded(
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(
                          top: AppDimensions.spacing32,
                          bottom: AppDimensions.spacing24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back',
                              style: textTheme.headlineMedium,
                            ),

                            const SizedBox(height: AppDimensions.spacing8),

                            Text(
                              'Sign in to your FINLYY '
                              'account.',
                              style: textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                              ),
                            ),

                            const SizedBox(height: AppDimensions.spacing32),

                            IgnorePointer(
                              ignoring: isBusy,
                              child: _buildForm(),
                            ),

                            if (authenticationError != null)
                              _buildAuthenticationError(authenticationError),

                            const SizedBox(height: AppDimensions.spacing24),

                            _buildFooter(
                              isPasswordLoading: controller.isLoading,
                              isBusy: isBusy,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
