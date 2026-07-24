import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/network/network.dart';
import '../../../../l10n/l10n.dart';
import '../assets/assets.dart';
import '../mappers/mappers.dart';

class WeatherConditionImage extends StatelessWidget {
  const WeatherConditionImage({
    required this.conditionCode,
    required this.isDay,
    required this.apiIconUrl,
    required this.description,
    this.size = 96,
    super.key,
  });

  final int conditionCode;
  final bool isDay;
  final String? apiIconUrl;
  final String description;
  final double size;

  @override
  Widget build(BuildContext context) {
    final condition = mapWeatherVisualCondition(conditionCode);
    final localAsset = WeatherAssetResolver.resolve(
      condition: condition,
      isDay: isDay,
    );
    final localizations = AppLocalizations.of(context);

    return Semantics(
      key: const Key('weather_condition_semantics'),
      image: true,
      label: localizations.weatherIconLabel(description),
      child: SizedBox.square(
        key: const Key('weather_condition_image'),
        dimension: size,
        child: localAsset == null
            ? _buildApiIcon(context)
            : SvgPicture.asset(
                localAsset,
                key: const Key('weather_condition_local_asset'),
                width: size,
                height: size,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) {
                  return _buildApiIcon(context);
                },
              ),
      ),
    );
  }

  Widget _buildApiIcon(BuildContext context) {
    final value = apiIconUrl;
    final normalizedUrl =
        value == null ? '' : normalizeWeatherApiIconUrl(value);
    if (normalizedUrl.isEmpty) {
      return _buildGenericFallback(context);
    }

    return Image.network(
      normalizedUrl,
      key: const Key('weather_condition_api_image'),
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }
        final indicatorSize = size < 48 ? size / 2 : 24.0;
        return Center(
          child: SizedBox.square(
            dimension: indicatorSize,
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
      errorBuilder: (context, error, stackTrace) {
        return _buildGenericFallback(context);
      },
    );
  }

  Widget _buildGenericFallback(BuildContext context) {
    return SizedBox.square(
      key: const Key('weather_condition_fallback'),
      dimension: size,
      child: SvgPicture.asset(
        WeatherAssetResolver.unknownAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.wb_cloudy_outlined,
            size: size * 0.8,
            color: Theme.of(context).colorScheme.primary,
          );
        },
      ),
    );
  }
}
