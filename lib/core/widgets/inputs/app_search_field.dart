import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/core/widgets/inputs/app_input_decoration.dart';
import 'package:flutter/material.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    this.placeholder = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = AppDimensions.radius4,
    this.height = AppDimensions.inputHeight,
    this.showSearchIcon = true,
    this.showClearButton = true,
    this.enabled = true,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String placeholder;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final double height;

  final bool showSearchIcon;
  final bool showClearButton;
  final bool enabled;
  final bool autofocus;

  void _clearSearch() {
    controller.clear();
    onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return SizedBox(
      height: height,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, child) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            autofocus: autofocus,
            autocorrect: false,
            enableSuggestions: false,
            maxLines: 1,
            textInputAction: TextInputAction.search,
            textAlignVertical: TextAlignVertical.center,
            cursorColor: colors.primary,
            style: textTheme.bodyMedium?.copyWith(
              color: enabled ? colors.onSurface : theme.disabledColor,
            ),
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            decoration:
                appInputDecoration(
                  context,
                  hintText: placeholder,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacing16,
                    vertical: AppDimensions.spacing12,
                  ),
                  fillColor: backgroundColor,
                  borderColor: borderColor,
                  borderRadius: borderRadius,
                ).copyWith(
                  isDense: true,
                  prefixIcon: showSearchIcon
                      ? Icon(
                          Icons.search,
                          color: enabled
                              ? colors.onSurfaceVariant
                              : theme.disabledColor,
                          size: 20,
                        )
                      : null,
                  suffixIcon: showClearButton && value.text.isNotEmpty
                      ? IconButton(
                          onPressed: enabled ? _clearSearch : null,
                          tooltip: 'Clear search',
                          icon: Icon(
                            Icons.close,
                            color: enabled
                                ? colors.onSurfaceVariant
                                : theme.disabledColor,
                            size: 18,
                          ),
                        )
                      : null,
                ),
          );
        },
      ),
    );
  }
}
