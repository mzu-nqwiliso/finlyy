import 'package:finly/app/theme/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

class CurrencyListTile extends StatelessWidget {
  const CurrencyListTile({
    super.key,
    required this.currency,
    required this.onTap,
    this.isSelected = false,
    this.enabled = true,
  });

  final FiatCurrency currency;
  final VoidCallback onTap;

  final bool isSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Material(
      color: isSelected
          ? colors.primary.withValues(alpha: 0.15)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppDimensions.radius4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacing12,
            vertical: AppDimensions.spacing12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  currency.name,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacing16),
              Text(currency.code, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
