import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';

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
          background: Color(0xFFEFF5FF),
          border: Color(0xFFE5EEFF),
          iconColor: Color(0xFF2563EB),
          titleColor: Color(0xFF163B7A),
          messageColor: Color(0xFF2B3A55),
          icon: Icons.lightbulb_outline,
        );
      case WeatherNoticeStyle.success:
        return const _NoticeColors(
          background: Color(0xFFEAF8EC),
          border: Color(0xFFD3EFD9),
          iconColor: Color(0xFF4CAF50),
          titleColor: Color(0xFF245E2B),
          messageColor: Color(0xFF2D4433),
          icon: Icons.check_circle,
        );
      case WeatherNoticeStyle.warning:
        return const _NoticeColors(
          background: Color(0xFFFFF7E3),
          border: Color(0xFFFFE2A8),
          iconColor: Color(0xFFF6A609),
          titleColor: Color(0xFF7A4B00),
          messageColor: Color(0xFF3D3324),
          icon: Icons.access_time,
        );
    }
  }
}
