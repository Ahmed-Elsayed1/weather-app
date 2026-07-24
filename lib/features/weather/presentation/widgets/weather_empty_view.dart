import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';

class WeatherEmptyView extends StatelessWidget {
  const WeatherEmptyView({
    required this.title,
    required this.message,
    required this.imageLabel,
    super.key,
  });

  final String title;
  final String message;
  final String imageLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      key: const Key('weather_empty_card'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CustomPaint(
          painter: _DashedBorderPainter(
            color: colorScheme.primary.withValues(alpha: 0.22),
          ),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: Semantics(
              image: true,
              label: imageLabel,
              child: Image.asset(
                'assets/images/weather_search_illustration.png',
                key: const Key('weather_search_illustration'),
                height: 150,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 150,
                    child: Icon(
                      Icons.cloud_outlined,
                      key: Key('weather_search_illustration_fallback'),
                      size: 92,
                      color: AppColors.illustrationAccent,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.textHeading,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.35,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 8.0;
    const gap = 6.0;
    final radius = BorderRadius.circular(18).toRRect(Offset.zero & size);
    final path = Path()..addRRect(radius);
    final metrics = path.computeMetrics();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final metric in metrics) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
