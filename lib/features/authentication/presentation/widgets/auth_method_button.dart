import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';

class AuthMethodButton extends StatelessWidget {
  const AuthMethodButton({
    super.key,
    required this.label,
    required this.leading,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppButton(
      label: label,
      variant: AppButtonVariant.outlined,
      height: 48,
      leading: SizedBox(width: 24, child: Center(child: leading)),
      isLoading: isLoading,
      onPressed: onPressed,
      textStyle: textTheme.bodySmall,
    );
  }
}
