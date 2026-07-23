import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/current_weather.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({required this.weather, super.key});

  final CurrentWeather weather;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final temperature = NumberFormat(
      '0.#',
      locale,
    ).format(weather.temperatureCelsius);

    return Card(
      key: const Key('current_weather_card'),
      child: Padding(
        padding: AppSpacing.card,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final useHorizontalLayout = constraints.maxWidth >= 420;
            final details = _WeatherDetails(
              cityName: weather.cityName,
              temperature: localizations.temperatureCelsius(temperature),
              description: weather.description,
              lastUpdatedLabel: localizations.lastUpdated(
                DateFormat.yMMMd(
                  locale,
                ).add_jm().format(weather.fetchedAt.toLocal()),
              ),
            );
            final icon = _WeatherIcon(
              iconUrl: weather.iconUrl,
              semanticsLabel: localizations.weatherIconLabel(
                weather.description,
              ),
            );

            if (!useHorizontalLayout) {
              return Column(
                children: [
                  icon,
                  const SizedBox(height: AppSpacing.lg),
                  details,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: details),
                const SizedBox(width: AppSpacing.lg),
                icon,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WeatherDetails extends StatelessWidget {
  const _WeatherDetails({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.lastUpdatedLabel,
  });

  final String cityName;
  final String temperature;
  final String description;
  final String lastUpdatedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          cityName,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
          softWrap: true,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          temperature,
          style: theme.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
          softWrap: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          description,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
          softWrap: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.schedule_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                lastUpdatedLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeatherIcon extends StatelessWidget {
  const _WeatherIcon({required this.iconUrl, required this.semanticsLabel});

  final String? iconUrl;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final value = iconUrl;
    if (value == null) {
      return _fallbackIcon(context);
    }

    return Semantics(
      image: true,
      label: semanticsLabel,
      child: Image.network(
        value,
        key: const Key('weather_condition_image'),
        width: 112,
        height: 112,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return SizedBox.square(
            dimension: 112,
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
        errorBuilder: (context, error, stackTrace) => _fallbackIcon(context),
      ),
    );
  }

  Widget _fallbackIcon(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticsLabel,
      child: Icon(
        Icons.cloud_outlined,
        key: const Key('weather_condition_fallback'),
        size: 96,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
