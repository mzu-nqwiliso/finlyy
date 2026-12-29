import 'package:flutter/material.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';

enum AppButtonSize { sm, md, lg }

enum AppButtonVariant { primary, secondary, outlined, text }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.md,
    this.variant = AppButtonVariant.primary,
    this.backgroundColor,
    this.backgroundGradient,
    this.foregroundColor,
    this.borderColor,
    this.borderWidth = 1,
    this.height,
    this.width,
    this.fullWidth = true,
    this.borderRadius = AppDimensions.radius4,
    this.padding,
    this.textStyle,
    this.leading,
    this.trailing,
    this.iconSize,
    this.iconSpacing,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;

  final AppButtonSize size;
  final AppButtonVariant variant;

  final Color? backgroundColor;
  final Gradient? backgroundGradient;
  final Color? foregroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;

  final double? height;
  final double? width;
  final bool fullWidth;
  final EdgeInsetsGeometry? padding;

  final TextStyle? textStyle;
  final Widget? leading;
  final Widget? trailing;
  final double? iconSize;
  final double? iconSpacing;

  final bool isLoading;
  final bool enabled;

  double get _defaultHeight => switch (size) {
    AppButtonSize.sm => 40,
    AppButtonSize.md => AppDimensions.buttonHeight,
    AppButtonSize.lg => 60,
  };

  EdgeInsetsGeometry get _defaultPadding => switch (size) {
    AppButtonSize.sm => const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing12,
    ),
    AppButtonSize.md => const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing20,
    ),
    AppButtonSize.lg => const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacing24,
    ),
  };

  TextStyle get _defaultTextStyle => switch (size) {
    AppButtonSize.sm => AppTextStyles.labelLarge.copyWith(fontSize: 13),
    AppButtonSize.md => AppTextStyles.labelLarge,
    AppButtonSize.lg => AppTextStyles.labelLarge.copyWith(fontSize: 16),
  };

  double get _defaultIconSize => switch (size) {
    AppButtonSize.sm => 16,
    AppButtonSize.md => 20,
    AppButtonSize.lg => 24,
  };

  double get _defaultIconSpacing => switch (size) {
    AppButtonSize.sm => 6,
    AppButtonSize.md => AppDimensions.spacing8,
    AppButtonSize.lg => 10,
  };

  double get _loaderSize => switch (size) {
    AppButtonSize.sm => 16,
    AppButtonSize.md => 22,
    AppButtonSize.lg => 24,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final defaultBackground = switch (variant) {
      AppButtonVariant.primary => colors.primary,
      AppButtonVariant.secondary => colors.secondaryContainer,
      AppButtonVariant.outlined || AppButtonVariant.text => Colors.transparent,
    };
    final buttonColor = backgroundColor ?? defaultBackground;

    final defaultForeground = switch (variant) {
      AppButtonVariant.primary => colors.onPrimary,
      AppButtonVariant.secondary => colors.onSecondaryContainer,
      AppButtonVariant.outlined => colors.onSurface,
      AppButtonVariant.text => colors.secondary,
    };
    final textColor = foregroundColor ?? defaultForeground;

    final resolvedBorderColor =
        borderColor ??
        (variant == AppButtonVariant.outlined ? colors.outline : null);

    final isEnabled = enabled && onPressed != null && !isLoading;
    final gradient = isEnabled || isLoading ? backgroundGradient : null;
    final isFilled =
        variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.secondary;

    // Existing screens with explicit colours retain their previous styling.
    final defaultDisabledBackground = isFilled
        ? colors.surfaceContainerHighest
        : Colors.transparent;
    final disabledBackground = isLoading || backgroundColor != null
        ? buttonColor
        : defaultDisabledBackground;

    final hasCustomColors = foregroundColor != null || backgroundColor != null;
    final defaultDisabledForeground = hasCustomColors
        ? textColor.withValues(alpha: 0.7)
        : theme.disabledColor;
    final disabledForeground = isLoading
        ? textColor
        : defaultDisabledForeground;

    final labelStyle = textStyle ?? _defaultTextStyle;
    final resolvedIconSize = iconSize ?? _defaultIconSize;
    final resolvedIconSpacing = iconSpacing ?? _defaultIconSpacing;

    return SizedBox(
      width: width ?? (fullWidth ? double.infinity : null),
      height: height ?? _defaultHeight,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          backgroundBuilder: gradient == null
              ? null
              : (context, states, child) => Ink(
                  decoration: BoxDecoration(gradient: gradient),
                  child: child,
                ),
          foregroundColor: textColor,
          disabledBackgroundColor: disabledBackground,
          disabledForegroundColor: disabledForeground,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          minimumSize: Size.zero,
          textStyle: labelStyle,
          padding: padding ?? _defaultPadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          side: resolvedBorderColor != null
              ? BorderSide(color: resolvedBorderColor, width: borderWidth)
              : BorderSide.none,
        ),
        child: isLoading
            ? SizedBox(
                width: _loaderSize,
                height: _loaderSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              )
            : IconTheme.merge(
                data: IconThemeData(size: resolvedIconSize),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      SizedBox(width: resolvedIconSpacing),
                    ],

                    Flexible(child: Text(label, textAlign: TextAlign.center)),

                    if (trailing != null) ...[
                      SizedBox(width: resolvedIconSpacing),
                      trailing!,
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
