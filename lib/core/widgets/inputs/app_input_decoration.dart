import 'package:finly/app/theme/app_dimensions.dart';
import 'package:flutter/material.dart';

InputDecoration appInputDecoration(
  BuildContext context, {
  required String hintText,
  required EdgeInsets contentPadding,
  bool hasError = false,
  Color? fillColor,
  Color? borderColor,
  double borderRadius = AppDimensions.radius4,
}) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final outline = borderColor ?? colors.outline;

  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(borderRadius),
    borderSide: BorderSide(color: hasError ? colors.error : color),
  );

  return InputDecoration(
    hintText: hintText,
    hintStyle: theme.textTheme.bodyMedium,
    filled: true,
    fillColor: fillColor ?? colors.surface,
    contentPadding: contentPadding,
    enabledBorder: border(outline),
    focusedBorder: border(colors.onSurfaceVariant),
    disabledBorder: border(outline.withValues(alpha: 0.6)),
  );
}
