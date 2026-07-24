import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/theme.dart';
import '../../../../l10n/l10n.dart';
import '../cubit/cubit.dart';
import '../widgets/widgets.dart';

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
    // Startup cache loading may populate an untouched field, but must never
    // replace text that the user has already started editing.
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
        backgroundColor: AppColors.pageBackground,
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
                            AppColors.headerGradientStart,
                            AppColors.headerGradientMiddle,
                            AppColors.headerGradientEnd,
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
                              child: WeatherTopArea(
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
                              child: WeatherContentPanel(
                                child: WeatherResultArea(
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
