import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/weather_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/weather_cubit.dart';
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

    switch (state.status) {
      case WeatherStatus.loading:
        return Semantics(
          label: localizations.loadingWeather,
          child: WeatherLoadingView(
            title: localizations.loadingWeather,
            subtitle: localizations.loadingSubtitle,
            tipTitle: localizations.tipTitle,
            tipMessage: localizations.loadingTipMessage,
          ),
        );
      case WeatherStatus.success:
        return _weatherCard(
          localizations.dataUpdatedTitle,
          localizations.dataUpdatedMessage,
          WeatherNoticeStyle.success,
        );
      case WeatherStatus.cachedSuccess:
        return _cachedWeatherCard(context);
      case WeatherStatus.error:
        return _errorView(context);
      case WeatherStatus.invalidInput:
      case WeatherStatus.initial:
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

  Widget _cachedWeatherCard(BuildContext context) {
    final weather = state.weather;
    if (weather == null) {
      return const SizedBox.shrink();
    }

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
    String noticeTitle,
    String noticeMessage,
    WeatherNoticeStyle noticeStyle,
  ) {
    final weather = state.weather;
    if (weather == null) {
      return const SizedBox.shrink();
    }

    return CurrentWeatherCard(
      weather: weather,
      noticeTitle: noticeTitle,
      noticeMessage: noticeMessage,
      noticeStyle: noticeStyle,
    );
  }

  Widget _errorView(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final failure = state.failure;
    final isInvalidCity = failure == WeatherFailure.invalidCity;

    return WeatherErrorView(
      title: _failureTitle(localizations, failure),
      message: isInvalidCity
          ? localizations.invalidCityError(state.submittedQuery ?? '')
          : _failureMessage(localizations, failure),
      secondaryMessage:
          isInvalidCity ? localizations.invalidCityGuidance : null,
      tipTitle: isInvalidCity ? localizations.tipTitle : null,
      tipMessage: isInvalidCity ? localizations.invalidCityTipMessage : null,
      retryLabel: _isRetryable(failure) ? localizations.retryButton : null,
      onRetry: _isRetryable(failure) ? onRetry : null,
    );
  }

  bool _isRetryable(WeatherFailure? failure) {
    return failure == WeatherFailure.network ||
        failure == WeatherFailure.service ||
        failure == null;
  }

  String _failureTitle(
    AppLocalizations localizations,
    WeatherFailure? failure,
  ) {
    switch (failure) {
      case WeatherFailure.invalidCity:
        return localizations.invalidCityTitle;
      case WeatherFailure.network:
        return localizations.networkErrorTitle;
      case WeatherFailure.service:
      case null:
        return localizations.serviceErrorTitle;
    }
  }

  String _failureMessage(
    AppLocalizations localizations,
    WeatherFailure? failure,
  ) {
    switch (failure) {
      case WeatherFailure.invalidCity:
        return localizations.invalidCityGuidance;
      case WeatherFailure.network:
        return localizations.networkError;
      case WeatherFailure.service:
      case null:
        return localizations.serviceError;
    }
  }
}
