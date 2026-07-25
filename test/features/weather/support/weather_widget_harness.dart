import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/app_theme.dart';
import 'package:weather_app/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_app/features/weather/presentation/pages/weather_page.dart';
import 'package:weather_app/l10n/generated/app_localizations.dart';

Future<void> pumpWeatherPage(
  WidgetTester tester, {
  required WeatherCubit cubit,
  Size surfaceSize = const Size(800, 700),
  double textScale = 1,
  Key? repaintBoundaryKey,
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));

  Widget home = const WeatherPage();
  if (repaintBoundaryKey != null) {
    home = RepaintBoundary(key: repaintBoundaryKey, child: home);
  }

  await tester.pumpWidget(
    BlocProvider<WeatherCubit>.value(
      value: cubit,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);
          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          );
        },
        home: home,
      ),
    ),
  );
  await tester.pump();
}
