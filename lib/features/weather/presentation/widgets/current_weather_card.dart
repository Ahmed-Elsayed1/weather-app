import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/current_weather.dart';
import 'weather_notice.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    required this.weather,
    required this.noticeTitle,
    required this.noticeMessage,
    required this.noticeStyle,
    super.key,
  });

  final CurrentWeather weather;
  final String noticeTitle;
  final String noticeMessage;
  final WeatherNoticeStyle noticeStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('current_weather_card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: _WeatherDetails(weather: weather),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        WeatherNotice(
          title: noticeTitle,
          message: noticeMessage,
          style: noticeStyle,
        ),
      ],
    );
  }
}

class _WeatherDetails extends StatelessWidget {
  const _WeatherDetails({required this.weather});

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
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weather.cityName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF111827),
                    ),
                    softWrap: true,
                  ),
                  if (country != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      country,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF374151),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        localizations.temperatureCelsius(
                          _formatNumber(locale, weather.temperatureCelsius),
                        ),
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: const Color(0xFF111827),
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
            _WeatherIcon(
              iconUrl: weather.iconUrl,
              semanticsLabel: localizations.weatherIconLabel(
                weather.description,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          weather.description,
          style: theme.textTheme.titleMedium?.copyWith(
            color: const Color(0xFF111827),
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
              color: const Color(0xFF4B5563),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        ..._metricRows(context, localizations, locale),
      ],
    );
  }

  List<Widget> _metricRows(
    BuildContext context,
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
        _WeatherMetricRow(
          icon: Icons.water_drop_outlined,
          label: localizations.humidityLabel,
          value: localizations.humidityValue(humidity.toString()),
        ),
      );
    }
    if (wind != null) {
      rows.add(
        _WeatherMetricRow(
          icon: Icons.air,
          label: localizations.windLabel,
          value: localizations.windValue(_formatNumber(locale, wind)),
        ),
      );
    }
    if (pressure != null) {
      rows.add(
        _WeatherMetricRow(
          icon: Icons.speed_outlined,
          label: localizations.pressureLabel,
          value: localizations.pressureValue(_formatNumber(locale, pressure)),
        ),
      );
    }
    rows.add(
      _WeatherMetricRow(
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

class _WeatherMetricRow extends StatelessWidget {
  const _WeatherMetricRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF2563EB)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF344054),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF111827),
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.end,
          ),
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
        width: 104,
        height: 104,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return SizedBox.square(
            dimension: 104,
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
      child: const Icon(
        Icons.wb_cloudy_outlined,
        key: Key('weather_condition_fallback'),
        size: 88,
        color: Color(0xFFFFB020),
      ),
    );
  }
}
