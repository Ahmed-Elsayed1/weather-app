import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';
import '../../../../core/error/error.dart';
import '../../../../l10n/l10n.dart';
import '../cubit/cubit.dart';
import 'cached_weather_banner.dart';
import 'city_search_form.dart';

class WeatherTopArea extends StatelessWidget {
  const WeatherTopArea({
    super.key,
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
                    color: AppColors.surface,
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
