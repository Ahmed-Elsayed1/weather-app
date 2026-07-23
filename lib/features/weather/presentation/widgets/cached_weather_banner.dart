import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';

class CachedWeatherBanner extends StatelessWidget {
  const CachedWeatherBanner({
    required this.title,
    required this.message,
    required this.lastUpdatedLabel,
    super.key,
  });

  final String title;
  final String message;
  final String lastUpdatedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const amber = Color(0xFFFFB020);

    return Container(
      key: const Key('cached_weather_banner'),
      width: double.infinity,
      padding: AppSpacing.panel,
      decoration: BoxDecoration(
        color: amber.withValues(alpha: 0.12),
        borderRadius: AppRadius.large,
        border: Border.all(color: amber.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.offline_bolt_outlined,
            color: Color(0xFFB26A00),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF7A4B00),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  lastUpdatedLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
