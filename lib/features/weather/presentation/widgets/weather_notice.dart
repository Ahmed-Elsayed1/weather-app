import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';

enum WeatherNoticeStyle { tip, success, warning }

class WeatherNotice extends StatelessWidget {
  const WeatherNotice({
    required this.title,
    required this.message,
    required this.style,
    super.key,
  });

  final String title;
  final String message;
  final WeatherNoticeStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _NoticeColors.forStyle(style);

    return Container(
      key: Key('weather_notice_${style.name}'),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: AppRadius.medium,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(colors.icon, color: colors.iconColor, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.titleColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.messageColor,
                    fontWeight: FontWeight.w500,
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

final class _NoticeColors {
  const _NoticeColors({
    required this.background,
    required this.border,
    required this.iconColor,
    required this.titleColor,
    required this.messageColor,
    required this.icon,
  });

  final Color background;
  final Color border;
  final Color iconColor;
  final Color titleColor;
  final Color messageColor;
  final IconData icon;

  static _NoticeColors forStyle(WeatherNoticeStyle style) {
    switch (style) {
      case WeatherNoticeStyle.tip:
        return const _NoticeColors(
          background: AppColors.tipBackground,
          border: AppColors.tipBorder,
          iconColor: AppColors.primaryIcon,
          titleColor: AppColors.tipTitle,
          messageColor: AppColors.tipMessage,
          icon: Icons.lightbulb_outline,
        );
      case WeatherNoticeStyle.success:
        return const _NoticeColors(
          background: AppColors.successBackground,
          border: AppColors.successBorder,
          iconColor: AppColors.successIcon,
          titleColor: AppColors.successTitle,
          messageColor: AppColors.successMessage,
          icon: Icons.check_circle,
        );
      case WeatherNoticeStyle.warning:
        return const _NoticeColors(
          background: AppColors.warningBackground,
          border: AppColors.warningBorder,
          iconColor: AppColors.warningIcon,
          titleColor: AppColors.warningTitle,
          messageColor: AppColors.warningMessage,
          icon: Icons.access_time,
        );
    }
  }
}
