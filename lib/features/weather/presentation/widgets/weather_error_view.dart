import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';
import 'weather_notice.dart';

class WeatherErrorView extends StatelessWidget {
  const WeatherErrorView({
    required this.title,
    required this.message,
    this.secondaryMessage,
    this.tipTitle,
    this.tipMessage,
    this.onRetry,
    this.retryLabel,
    super.key,
  });

  final String title;
  final String message;
  final String? secondaryMessage;
  final String? tipTitle;
  final String? tipMessage;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tipTitleValue = tipTitle;
    final tipMessageValue = tipMessage;

    return Column(
      key: const Key('weather_error_card'),
      children: [
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    border: Border.all(color: colorScheme.error, width: 2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.priority_high_rounded,
                    size: 40,
                    color: colorScheme.error,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textErrorBody,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (secondaryMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    secondaryMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textErrorBody,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (onRetry != null && retryLabel != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    key: const Key('weather_retry_button'),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(retryLabel!),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (tipTitleValue != null && tipMessageValue != null)
          WeatherNotice(
            title: tipTitleValue,
            message: tipMessageValue,
            style: WeatherNoticeStyle.tip,
          ),
      ],
    );
  }
}
