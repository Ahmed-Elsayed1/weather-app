import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';

class WeatherIcon extends StatelessWidget {
  const WeatherIcon({
    required this.iconUrl,
    required this.semanticsLabel,
    super.key,
  });

  final String? iconUrl;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final value = iconUrl;
    if (value == null) {
      return _fallbackIcon();
    }

    return Semantics(
      image: true,
      label: semanticsLabel,
      child: Image.network(
        value,
        key: const Key('weather_condition_image'),
        width: 96,
        height: 96,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return SizedBox.square(
            dimension: 96,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                value: loadingProgress.expectedTotalBytes == null
                    ? null
                    : loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
      ),
    );
  }

  Widget _fallbackIcon() {
    return Semantics(
      image: true,
      label: semanticsLabel,
      child: const Icon(
        Icons.wb_cloudy_outlined,
        key: Key('weather_condition_fallback'),
        size: 88,
        color: AppColors.accent,
      ),
    );
  }
}
