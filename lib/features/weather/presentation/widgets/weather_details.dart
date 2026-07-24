import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/theme.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/entities.dart';
import 'weather_condition_image.dart';
import 'weather_metric_row.dart';

class WeatherDetails extends StatelessWidget {
  const WeatherDetails({required this.weather, super.key});

  final CurrentWeather weather;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final country = weather.country;
    final feelsLike = weather.feelsLikeCelsius;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          weather.cityName,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
          softWrap: true,
        ),
        if (country != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            country,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        localizations.temperatureCelsius(
                          _formatNumber(locale, weather.temperatureCelsius),
                        ),
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            WeatherConditionImage(
              conditionCode: weather.conditionCode,
              isDay: weather.isDay,
              apiIconUrl: weather.apiIconUrl,
              description: weather.description,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          weather.description,
          style: theme.textTheme.titleMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
          softWrap: true,
        ),
        if (feelsLike != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            localizations.feelsLikeTemperature(
              _formatNumber(locale, feelsLike),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        ..._metricRows(localizations, locale),
      ],
    );
  }

  List<Widget> _metricRows(
    AppLocalizations localizations,
    String locale,
  ) {
    final rows = <Widget>[];
    final humidity = weather.humidityPercent;
    final wind = weather.windKph;
    final pressure = weather.pressureMb;
    final observedAt = weather.observedAt ?? weather.fetchedAt;

    if (humidity != null) {
      rows.add(
        WeatherMetricRow(
          icon: Icons.water_drop_outlined,
          label: localizations.humidityLabel,
          value: localizations.humidityValue(humidity.toString()),
        ),
      );
    }
    if (wind != null) {
      rows.add(
        WeatherMetricRow(
          icon: Icons.air,
          label: localizations.windLabel,
          value: localizations.windValue(_formatNumber(locale, wind)),
        ),
      );
    }
    if (pressure != null) {
      rows.add(
        WeatherMetricRow(
          icon: Icons.speed_outlined,
          label: localizations.pressureLabel,
          value: localizations.pressureValue(_formatNumber(locale, pressure)),
        ),
      );
    }
    rows.add(
      WeatherMetricRow(
        icon: Icons.schedule_outlined,
        label: localizations.lastUpdatedMetricLabel,
        value: DateFormat.yMMMd(
          locale,
        ).add_jm().format(observedAt.toLocal()),
      ),
    );

    final widgets = <Widget>[];
    for (final row in rows) {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: AppSpacing.sm));
      }
      widgets.add(row);
    }
    return widgets;
  }

  String _formatNumber(String locale, num value) {
    return NumberFormat('0.#', locale).format(value);
  }
}
