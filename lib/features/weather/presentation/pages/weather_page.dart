import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../widgets/weather_notice.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final TextEditingController _cityController = TextEditingController();
  bool _hasUserEdited = false;
  bool _isApplyingControllerText = false;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  void _handleInputChanged(String _) {
    if (!_isApplyingControllerText) {
      _hasUserEdited = true;
    }
    context.read<WeatherCubit>().clearInputValidation();
  }

  void _submit() {
    final cubit = context.read<WeatherCubit>();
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

  void _syncControllerText(WeatherState state) {
    final weather = state.weather;
    final shouldUseCachedCity = state.status == WeatherStatus.cachedSuccess &&
        weather != null &&
        !_hasUserEdited &&
        _cityController.text.trim().isEmpty;
    final submittedQuery = state.submittedQuery;
    final shouldUseSubmittedQuery = submittedQuery != null &&
        submittedQuery.isNotEmpty &&
        !_hasUserEdited &&
        _cityController.text.trim().isEmpty;

    String? nextText;
    if (shouldUseCachedCity) {
      nextText = weather.cityName;
    } else if (shouldUseSubmittedQuery) {
      nextText = submittedQuery;
    }

    if (nextText == null || nextText == _cityController.text) {
      return;
    }

    _isApplyingControllerText = true;
    _cityController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
    _isApplyingControllerText = false;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFEAF3FF),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: BlocConsumer<WeatherCubit, WeatherState>(
                  listener: (context, state) => _syncControllerText(state),
                  builder: (context, state) {
                    final isLoading = state.status == WeatherStatus.loading;
                    final fieldError =
                        state.status == WeatherStatus.invalidInput
                            ? localizations.emptyCityError
                            : null;

                    return DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF2C66E7),
                            Color(0xFF86A8F2),
                            Color(0xFF84A6F1),
                          ],
                          stops: [0, 0.5, 1],
                        ),
                      ),
                      child: SafeArea(
                        bottom: false,
                        child: CustomScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          slivers: [
                            SliverToBoxAdapter(
                              child: _WeatherTopArea(
                                state: state,
                                controller: _cityController,
                                fieldError: fieldError,
                                isLoading: isLoading,
                                onChanged: _handleInputChanged,
                                onSubmitted: (_) => _submit(),
                                onSearch: _submit,
                              ),
                            ),
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: _WeatherContentPanel(
                                child: _WeatherResultArea(
                                  state: state,
                                  onRetry: _retry,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WeatherTopArea extends StatelessWidget {
  const _WeatherTopArea({
    required this.state,
    required this.controller,
    required this.fieldError,
    required this.isLoading,
    required this.onChanged,
    required this.onSubmitted,
    required this.onSearch,
  });

  final WeatherState state;
  final TextEditingController controller;
  final String? fieldError;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final showCachedBanner = state.status == WeatherStatus.cachedSuccess;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showCachedBanner)
            CachedWeatherBanner(
              title: _cachedTitle(localizations, state.failure),
              message: _cachedMessage(localizations, state.failure),
            )
          else
            Text(
              localizations.appTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: AppSpacing.lg),
          CitySearchForm(
            controller: controller,
            label: localizations.cityNameLabel,
            hint: localizations.cityNameHint,
            buttonLabel: localizations.searchButton,
            errorText: fieldError,
            isLoading: isLoading,
            loadingQuery: state.submittedQuery,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            onSearch: onSearch,
          ),
        ],
      ),
    );
  }

  String _cachedMessage(
    AppLocalizations localizations,
    WeatherFailure? failure,
  ) {
    if (failure == WeatherFailure.service) {
      return localizations.cachedServiceMessage;
    }
    if (failure == WeatherFailure.network) {
      return localizations.cachedOfflineMessage;
    }
    return localizations.cachedStartupMessage;
  }

  String _cachedTitle(
    AppLocalizations localizations,
    WeatherFailure? failure,
  ) {
    return failure == null
        ? localizations.savedDataTitle
        : localizations.offlineModeTitle;
  }
}

class _WeatherContentPanel extends StatelessWidget {
  const _WeatherContentPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: child,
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
