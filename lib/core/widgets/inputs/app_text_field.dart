import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.label = '',
    this.placeholder = '',
    this.prefixText,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.enableAutofill = false,
    this.errorText,
    this.supportingText,
    this.showClearButton = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autocorrect = false,
    this.enableSuggestions = false,
    this.borderRadius = AppDimensions.radius4,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;

  final String label;
  final String placeholder;
  final String? prefixText;

  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool enableAutofill;

  final String? errorText;
  final String? supportingText;

  final bool showClearButton;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool autocorrect;
  final bool enableSuggestions;

  final double borderRadius;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  static const Duration _labelAnimationDuration = Duration(milliseconds: 160);

  late final FocusNode _internalFocusNode;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode;

  bool get _hasLabel => widget.label.isNotEmpty;

  bool get _shouldFloatLabel =>
      _hasLabel && (_focusNode.hasFocus || widget.controller.text.isNotEmpty);

  bool get _hasError =>
      widget.errorText != null && widget.errorText!.isNotEmpty;

  String? get _message {
    if (_hasError) {
      return widget.errorText;
    }

    return widget.supportingText;
  }

  bool get _showClearButton =>
      widget.showClearButton &&
      _focusNode.hasFocus &&
      widget.controller.text.isNotEmpty &&
      widget.enabled &&
      !widget.readOnly;

  String? get _hintText {
    if (widget.placeholder.isEmpty) {
      return null;
    }

    if (!_hasLabel) {
      return widget.placeholder;
    }

    if (!_shouldFloatLabel || widget.placeholder == widget.label) {
      return null;
    }

    return widget.placeholder;
  }

  @override
  void initState() {
    super.initState();

    _internalFocusNode = FocusNode();

    _focusNode.addListener(_handleFocusChanged);
    widget.controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      final previousFocusNode = oldWidget.focusNode ?? _internalFocusNode;

      previousFocusNode.removeListener(_handleFocusChanged);
      _focusNode.addListener(_handleFocusChanged);
    }

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleTextChanged);
      widget.controller.addListener(_handleTextChanged);
    }
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleTextChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _clearText() {
    widget.controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  Color _borderColor(ColorScheme colors) {
    if (_hasError) {
      return colors.error;
    }

    if (!widget.enabled) {
      return colors.outline.withValues(alpha: 0.6);
    }

    if (_focusNode.hasFocus) {
      return colors.onSurfaceVariant;
    }

    return colors.outline;
  }

  Color _labelColor(ThemeData theme) {
    if (_hasError) {
      return theme.colorScheme.error;
    }

    if (!widget.enabled) {
      return theme.disabledColor;
    }

    return theme.colorScheme.onSurfaceVariant;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChanged);
    widget.controller.removeListener(_handleTextChanged);
    _internalFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textColor = widget.enabled ? colors.onSurface : theme.disabledColor;
    final labelColor = _labelColor(theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: AppDimensions.inputHeight,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: _borderColor(colors), width: 1),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                label: _hasLabel ? widget.label : null,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  readOnly: widget.readOnly,
                  autofocus: widget.autofocus,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  textCapitalization: widget.textCapitalization,
                  inputFormatters: widget.inputFormatters,
                  autofillHints: widget.enableAutofill
                      ? widget.autofillHints
                      : null,
                  autocorrect: widget.autocorrect,
                  enableSuggestions: widget.enableSuggestions,
                  maxLines: 1,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: AppTextStyles.bodyLarge.copyWith(color: textColor),
                  cursorColor: colors.primary,
                  decoration: InputDecoration(
                    hintText: _hintText,
                    prefixText: !_hasLabel || _shouldFloatLabel
                        ? widget.prefixText
                        : null,
                    suffixIcon: _showClearButton
                        ? IconButton(
                            onPressed: _clearText,
                            tooltip: 'Clear',
                            padding: EdgeInsets.zero,
                            icon: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.onSurfaceVariant,
                                shape: BoxShape.circle,
                              ),
                              child: SizedBox.square(
                                dimension: 15,
                                child: Icon(
                                  Icons.close,
                                  size: 11,
                                  color: colors.surface,
                                ),
                              ),
                            ),
                          )
                        : null,
                    isDense: true,
                    contentPadding: EdgeInsets.fromLTRB(
                      AppDimensions.spacing16,
                      _hasLabel ? AppDimensions.spacing20 : 0,
                      AppDimensions.spacing16,
                      _hasLabel ? AppDimensions.spacing4 : 0,
                    ),
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    prefixStyle: AppTextStyles.bodyLarge.copyWith(
                      color: textColor,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                  ),
                ),
              ),

              if (_hasLabel)
                AnimatedPositioned(
                  duration: _labelAnimationDuration,
                  curve: Curves.easeOut,
                  top: _shouldFloatLabel ? 4 : 16,
                  left: AppDimensions.spacing16,
                  right: _showClearButton ? 48 : AppDimensions.spacing16,
                  child: IgnorePointer(
                    child: AnimatedDefaultTextStyle(
                      duration: _labelAnimationDuration,
                      curve: Curves.easeOut,
                      style:
                          (_shouldFloatLabel
                                  ? AppTextStyles.bodySmall
                                  : AppTextStyles.bodyMedium)
                              .copyWith(height: 1.2),
                      child: Text(
                        widget.label,
                        style: TextStyle(color: labelColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        if (_message != null && _message!.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spacing8),

          Text(
            _message!,
            style: AppTextStyles.bodySmall.copyWith(
              color: _hasError ? colors.error : colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
