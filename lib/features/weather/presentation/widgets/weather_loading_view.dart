import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';
import 'weather_notice.dart';

class WeatherLoadingView extends StatelessWidget {
  const WeatherLoadingView({
    required this.title,
    required this.subtitle,
    required this.tipTitle,
    required this.tipMessage,
    super.key,
  });

  final String title;
  final String subtitle;
  final String tipTitle;
  final String tipMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      key: const Key('weather_loading_card'),
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 78,
                  child: CircularProgressIndicator(
                    key: const Key('weather_loading_indicator'),
                    strokeWidth: 5,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textHeading,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        WeatherNotice(
          title: tipTitle,
          message: tipMessage,
          style: WeatherNoticeStyle.tip,
        ),
      ],
    );
  }
}
