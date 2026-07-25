import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_state.dart';

import '../../../../core/error/error.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/current_weather.dart';
import 'current_weather_card.dart';
import 'weather_empty_view.dart';
import 'weather_error_view.dart';
import 'weather_loading_view.dart';
import 'weather_notice.dart';

class WeatherResultArea extends StatelessWidget {
  const WeatherResultArea({
    super.key,
    required this.state,
    required this.onRetry,
  });

  final WeatherState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    switch (state) {
      case WeatherLoading():
        return Semantics(
          label: localizations.loadingWeather,
          child: WeatherLoadingView(
            title: localizations.loadingWeather,
            subtitle: localizations.loadingSubtitle,
            tipTitle: localizations.tipTitle,
            tipMessage: localizations.loadingTipMessage,
          ),
        );
      case WeatherSuccess(:final weather):
        return _weatherCard(
          weather,
          localizations.dataUpdatedTitle,
          localizations.dataUpdatedMessage,
          WeatherNoticeStyle.success,
        );
      case WeatherCachedOnStartup(:final weather):
        return _cachedWeatherCard(context, weather);
      case WeatherCachedFallback(:final weather):
        return _cachedWeatherCard(context, weather);
      case final WeatherError error:
        return _errorView(context, error);
      case WeatherInvalidInput():
      case WeatherInitial():
        return Center(
          child: SingleChildScrollView(
            child: WeatherEmptyView(
              title: localizations.emptyStateTitle,
              message: localizations.emptyInstruction,
              imageLabel: localizations.searchIllustrationLabel,
            ),
          ),
        );
    }
  }

  Widget _cachedWeatherCard(
    BuildContext context,
    CurrentWeather weather,
  ) {
    final localizations = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final timestamp = DateFormat.yMMMd(
      locale,
    ).add_jm().format(weather.fetchedAt.toLocal());
    final message = '${localizations.offlineDataMessage}\n'
        '${localizations.lastUpdated(timestamp)}';

    return CurrentWeatherCard(
      weather: weather,
      noticeTitle: localizations.offlineDataTitle,
      noticeMessage: message,
      noticeStyle: WeatherNoticeStyle.warning,
    );
  }

  Widget _weatherCard(
    CurrentWeather weather,
    String noticeTitle,
    String noticeMessage,
    WeatherNoticeStyle noticeStyle,
  ) {
    return CurrentWeatherCard(
      weather: weather,
      noticeTitle: noticeTitle,
      noticeMessage: noticeMessage,
      noticeStyle: noticeStyle,
    );
  }

  Widget _errorView(BuildContext context, WeatherError error) {
    final localizations = AppLocalizations.of(context);
    final failure = error.failure;
    final isInvalidCity = failure == WeatherFailure.invalidCity;

    return WeatherErrorView(
      title: _failureTitle(localizations, failure),
      message: isInvalidCity
          ? localizations.invalidCityError(error.submittedQuery)
          : _failureMessage(localizations, failure),
      secondaryMessage:
          isInvalidCity ? localizations.invalidCityGuidance : null,
      tipTitle: isInvalidCity ? localizations.tipTitle : null,
      tipMessage: isInvalidCity ? localizations.invalidCityTipMessage : null,
      retryLabel: _isRetryable(failure) ? localizations.retryButton : null,
      onRetry: _isRetryable(failure) ? onRetry : null,
    );
  }

  bool _isRetryable(WeatherFailure failure) {
    return failure == WeatherFailure.network ||
        failure == WeatherFailure.service;
  }

  String _failureTitle(
    AppLocalizations localizations,
    WeatherFailure failure,
  ) {
    switch (failure) {
      case WeatherFailure.invalidCity:
        return localizations.invalidCityTitle;
      case WeatherFailure.network:
        return localizations.networkErrorTitle;
      case WeatherFailure.service:
        return localizations.serviceErrorTitle;
    }
  }

  String _failureMessage(
    AppLocalizations localizations,
    WeatherFailure failure,
  ) {
    switch (failure) {
      case WeatherFailure.invalidCity:
        return localizations.invalidCityGuidance;
      case WeatherFailure.network:
        return localizations.networkError;
      case WeatherFailure.service:
        return localizations.serviceError;
    }
  }
}
