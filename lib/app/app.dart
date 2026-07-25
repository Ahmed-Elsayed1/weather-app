import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/features.dart';
import '../l10n/l10n.dart';
import 'theme/theme.dart';

export 'theme/theme.dart';

class WeatherApp extends StatefulWidget {
  const WeatherApp({
    required this.weatherCubit,
    required this.disposeDependencies,
    super.key,
  });

  final WeatherCubit weatherCubit;
  final Future<void> Function() disposeDependencies;

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.weatherCubit.loadCachedWeather());
  }

  @override
  void dispose() {
    unawaited(widget.disposeDependencies());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.weatherCubit,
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
