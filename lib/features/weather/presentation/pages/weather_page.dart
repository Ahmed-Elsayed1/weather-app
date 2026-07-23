import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/error/weather_failure.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/weather_cubit.dart';
import '../widgets/cached_weather_banner.dart';
import '../widgets/city_search_form.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/weather_empty_view.dart';
import '../widgets/weather_error_view.dart';
import '../widgets/weather_loading_view.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<WeatherCubit>();
    if (cubit.state.status == WeatherStatus.loading) {
      return;
    }
    FocusScope.of(context).unfocus();
    cubit.search(_cityController.text);
  }

  void _retry() {
    final cubit = context.read<WeatherCubit>();
    if (cubit.state.status == WeatherStatus.loading) {
      return;
    }
    FocusScope.of(context).unfocus();
    cubit.retry();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEAF3FF),
              Color(0xFFF8FBFF),
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 360;
              final horizontalPadding = compact ? AppSpacing.md : AppSpacing.lg;
              final verticalPadding =
                  constraints.maxHeight < 640 ? AppSpacing.md : AppSpacing.lg;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: BlocBuilder<WeatherCubit, WeatherState>(
                      builder: (context, state) {
                        final isLoading = state.status == WeatherStatus.loading;
                        final fieldError =
                            state.status == WeatherStatus.invalidInput
                                ? localizations.emptyCityError
                                : null;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _WeatherHeader(
                              title: localizations.appTitle,
                              subtitle: localizations.appSubtitle,
                              child: CitySearchForm(
                                controller: _cityController,
                                label: localizations.cityNameLabel,
                                hint: localizations.cityNameHint,
                                buttonLabel: localizations.searchButton,
                                errorText: fieldError,
                                isLoading: isLoading,
                                onChanged: (_) => context
                                    .read<WeatherCubit>()
                                    .clearInputValidation(),
                                onSubmitted: (_) => _submit(),
                                onSearch: _submit,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _WeatherResultArea(
                              state: state,
                              onRetry: _retry,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WeatherHeader extends StatelessWidget {
  const _WeatherHeader({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: AppSpacing.card,
      decoration: const BoxDecoration(
        borderRadius: AppRadius.extraLarge,
        boxShadow: AppShadows.card,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2F7DF6),
            Color(0xFF0F55D9),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: AppRadius.large,
                ),
                child: const Icon(
                  Icons.wb_cloudy_outlined,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimary.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}

class _WeatherResultArea extends StatelessWidget {
  const _WeatherResultArea({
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
          ),
        );
      case WeatherStatus.success:
        return _weatherCard();
      case WeatherStatus.cachedSuccess:
        return _cachedWeather(context);
      case WeatherStatus.error:
        return WeatherErrorView(
          title: _failureTitle(localizations, state.failure),
          message: _failureMessage(localizations, state.failure),
          retryLabel:
              _isRetryable(state.failure) ? localizations.retryButton : null,
          onRetry: _isRetryable(state.failure) ? onRetry : null,
        );
      case WeatherStatus.invalidInput:
      case WeatherStatus.initial:
        return WeatherEmptyView(
          title: localizations.emptyStateTitle,
          message: localizations.emptyInstruction,
        );
    }
  }

  Widget _weatherCard() {
    final weather = state.weather;
    if (weather == null) {
      return const SizedBox.shrink();
    }
    return CurrentWeatherCard(weather: weather);
  }

  Widget _cachedWeather(BuildContext context) {
    final weather = state.weather;
    if (weather == null) {
      return const SizedBox.shrink();
    }

    final localizations = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final timestamp = DateFormat.yMMMd(
      locale,
    ).add_jm().format(weather.fetchedAt.toLocal());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CachedWeatherBanner(
          title: _cachedTitle(localizations, state.failure),
          message: _cachedMessage(localizations, state.failure),
          lastUpdatedLabel: localizations.lastUpdated(timestamp),
        ),
        const SizedBox(height: AppSpacing.md),
        CurrentWeatherCard(weather: weather),
      ],
    );
  }

  bool _isRetryable(WeatherFailure? failure) {
    return failure == WeatherFailure.network ||
        failure == WeatherFailure.service ||
        failure == null;
  }

  String _cachedMessage(
    AppLocalizations localizations,
    WeatherFailure? failure,
  ) {
    if (failure == WeatherFailure.service) {
      return localizations.cachedServiceMessage;
    }
    return failure == WeatherFailure.network
        ? localizations.cachedOfflineMessage
        : localizations.cachedStartupMessage;
  }

  String _cachedTitle(
    AppLocalizations localizations,
    WeatherFailure? failure,
  ) {
    return failure == WeatherFailure.network
        ? localizations.offlineModeTitle
        : localizations.savedDataTitle;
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
        return localizations.invalidCityError;
      case WeatherFailure.network:
        return localizations.networkError;
      case WeatherFailure.service:
      case null:
        return localizations.serviceError;
    }
  }
}
