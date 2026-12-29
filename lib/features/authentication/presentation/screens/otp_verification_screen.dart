import 'dart:async';

import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/core/widgets/app_scaffold.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/core/widgets/inputs/app_input_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/email_auth_controller.dart';

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    required String phoneNumber,
    required this.onBack,
    this.onConfirm,
    this.onResend,
  }) : recipient = phoneNumber,
       isEmail = false;

  const OtpVerificationScreen.email({
    super.key,
    required String email,
    required this.onBack,
    this.onConfirm,
    this.onResend,
  }) : recipient = email,
       isEmail = true;

  final String recipient;
  final bool isEmail;

  final VoidCallback onBack;
  final FutureOr<void> Function(String code)? onConfirm;
  final FutureOr<void> Function()? onResend;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final TextEditingController _codeController = TextEditingController();

  static const int _codeLength = 6;
  static const int _resendInterval = 60;

  Timer? _resendTimer;
  DateTime? _resendAvailableAt;

  bool _isVerifying = false;
  bool _isResending = false;

  String? _verificationError;
  String? _resendError;

  String get _verificationCode => _codeController.text.replaceAll('-', '');

  bool get _isValid =>
      _verificationCode.length == _codeLength &&
      RegExp(r'^[0-9]+$').hasMatch(_verificationCode);

  bool get _isBusy => _isVerifying || _isResending;

  bool get _canConfirm => _isValid && !_isBusy && widget.onConfirm != null;

  bool get _canResend =>
      !_isBusy && _remainingSeconds == 0 && widget.onResend != null;

  int get _remainingSeconds {
    final availableAt = _resendAvailableAt;

    if (availableAt == null) return 0;

    final remaining = availableAt.difference(DateTime.now()).inMilliseconds;

    if (remaining <= 0) return 0;

    return (remaining / 1000).ceil();
  }

  String get _formattedCountdown {
    final remaining = _remainingSeconds;

    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');

    final seconds = (remaining % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  @override
  void initState() {
    super.initState();

    if (widget.isEmail) {
      _startResendCountdown();
    }
  }

  void _startResendCountdown() {
    _resendTimer?.cancel();

    _resendAvailableAt = DateTime.now().add(
      const Duration(seconds: _resendInterval),
    );

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {});

      if (_remainingSeconds == 0) {
        timer.cancel();
      }
    });
  }

  void _onCodeChanged(String value) {
    setState(() {
      _verificationError = null;
    });
  }

  void _onBackPressed() {
    if (_isBusy) return;

    FocusScope.of(context).unfocus();

    widget.onBack();
  }

  Future<void> _onConfirmPressed() async {
    if (!_canConfirm) return;

    final onConfirm = widget.onConfirm;

    if (onConfirm == null) return;

    final code = _verificationCode;

    FocusScope.of(context).unfocus();

    setState(() {
      _isVerifying = true;
      _verificationError = null;
      _resendError = null;
    });

    try {
      await Future<void>.sync(() => onConfirm(code));
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _verificationError = error is EmailAuthActionException
            ? error.message
            : 'Unable to verify the code. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _onResendPressed() async {
    if (!_canResend) return;

    final onResend = widget.onResend;

    if (onResend == null) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isResending = true;
      _resendError = null;
    });

    try {
      await Future<void>.sync(onResend);

      if (!mounted) return;

      if (widget.isEmail) {
        setState(() {
          _codeController.clear();
          _verificationError = null;

          _startResendCountdown();
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _resendError = error is EmailAuthActionException
            ? error.message
            : 'Unable to resend the verification code. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  Widget _buildHeading() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final headingStyle = textTheme.headlineLarge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Please enter the code', style: headingStyle),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              text: 'sent to ',
              children: [
                TextSpan(
                  text: widget.recipient,
                  style: headingStyle?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
            maxLines: 1,
            style: headingStyle,
          ),
        ),
      ],
    );
  }

  Widget _buildCodeInput() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final hasError = _verificationError != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: AppDimensions.inputHeight,
          child: TextField(
            controller: _codeController,
            enabled: !_isBusy,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [OtpInputFormatter()],
            autocorrect: false,
            enableSuggestions: false,
            cursorColor: colors.primary,
            style: textTheme.bodyLarge?.copyWith(
              color: _isBusy ? theme.disabledColor : colors.onSurface,
              letterSpacing: 1,
            ),
            onChanged: _onCodeChanged,
            onSubmitted: (_) => _onConfirmPressed(),
            decoration: appInputDecoration(
              context,
              hintText: 'Confirmation code',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing12,
                vertical: AppDimensions.spacing12,
              ),
              hasError: hasError,
            ),
          ),
        ),

        if (hasError) ...[
          const SizedBox(height: AppDimensions.spacing8),

          Text(
            _verificationError!,
            style: textTheme.bodySmall?.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }

  Widget _buildResendCode() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text("Didn't receive the code?", style: textTheme.bodySmall),

            TextButton(
              onPressed: _canResend ? _onResendPressed : null,
              style: TextButton.styleFrom(
                foregroundColor: colors.secondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacing4,
                ),
                minimumSize: const Size(0, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: _isResending
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : Text(
                      _remainingSeconds > 0
                          ? 'Resend in $_formattedCountdown'
                          : 'Resend code',
                      style: textTheme.bodySmall?.copyWith(
                        color: _canResend
                            ? colors.secondary
                            : colors.onSurfaceVariant,
                      ),
                    ),
            ),
          ],
        ),

        if (_resendError != null)
          Text(
            _resendError!,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.error),
          ),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        AppButton(
          label: 'Confirm code',
          enabled: _canConfirm,
          isLoading: _isVerifying,
          onPressed: _onConfirmPressed,
        ),

        const SizedBox(height: AppDimensions.spacing16),
      ],
    );
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _codeController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_isBusy) {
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
                onPressed: _isBusy ? null : _onBackPressed,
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
                        _buildHeading(),

                        const SizedBox(height: AppDimensions.spacing24),

                        _buildCodeInput(),

                        const SizedBox(height: AppDimensions.spacing4),

                        _buildResendCode(),
                      ],
                    ),
                  ),
                ),
              ),

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class OtpInputFormatter extends TextInputFormatter {
  static final RegExp _nonDigits = RegExp(r'[^0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(_nonDigits, '');

    if (oldValue.text.endsWith('-') &&
        newValue.text == oldValue.text.replaceAll('-', '')) {
      digits = digits.substring(0, digits.length - 1);
    }

    if (digits.length > 6) {
      digits = digits.substring(0, 6);
    }

    final formatted = digits.length >= 3
        ? '${digits.substring(0, 3)}-${digits.substring(3)}'
        : digits;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
