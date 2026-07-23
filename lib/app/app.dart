import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/config/app_dependencies.dart';
import '../features/weather/presentation/pages/weather_page.dart';
import '../l10n/generated/app_localizations.dart';
import 'theme/app_theme.dart';

class WeatherApp extends StatefulWidget {
  const WeatherApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.dependencies.weatherCubit.loadCachedWeather());
  }

  @override
  void dispose() {
    unawaited(widget.dependencies.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.dependencies.weatherCubit,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        home: const WeatherPage(),
      ),
    );
  }
}
