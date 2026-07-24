import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/app/theme/theme.dart';
import 'package:weather_app/features/weather/presentation/widgets/widgets.dart';
import 'package:weather_app/l10n/l10n.dart';

void main() {
  testWidgets('known condition renders a local SVG instead of a network image',
      (
    tester,
  ) async {
    await _pumpImage(tester, conditionCode: 1000, isDay: true);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('weather_condition_local_asset')),
      findsOneWidget,
    );
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(
      find.byKey(const Key('weather_condition_api_image')),
      findsNothing,
    );
  });

  testWidgets('clear weather selects distinct day and night assets', (
    tester,
  ) async {
    await _pumpImage(tester, conditionCode: 1000, isDay: true);
    await tester.pumpAndSettle();

    SvgPicture picture = tester.widget(
      find.byKey(const Key('weather_condition_local_asset')),
    );
    SvgAssetLoader loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.assetName, 'assets/weather/meteocons/clear_day.svg');

    await _pumpImage(tester, conditionCode: 1000, isDay: false);
    await tester.pumpAndSettle();

    picture = tester.widget(
      find.byKey(const Key('weather_condition_local_asset')),
    );
    loader = picture.bytesLoader as SvgAssetLoader;
    expect(loader.assetName, 'assets/weather/meteocons/clear_night.svg');
  });

  testWidgets('unknown condition renders the WeatherAPI image', (tester) async {
    await _pumpImage(tester, conditionCode: -1, isDay: true);

    expect(
      find.byKey(const Key('weather_condition_api_image')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('weather_condition_local_asset')),
      findsNothing,
    );
  });

  testWidgets('failed WeatherAPI image renders the local generic fallback', (
    tester,
  ) async {
    await _pumpImage(
      tester,
      conditionCode: -1,
      isDay: true,
      apiIconUrl: 'https://invalid.test/weather.png',
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('weather_condition_fallback')),
      findsOneWidget,
    );
  });

  testWidgets('empty WeatherAPI image renders the local generic fallback', (
    tester,
  ) async {
    await _pumpImage(
      tester,
      conditionCode: -1,
      isDay: false,
      apiIconUrl: ' ',
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('weather_condition_fallback')),
      findsOneWidget,
    );
  });

  testWidgets('semantic label contains the weather description', (
    tester,
  ) async {
    await _pumpImage(tester, conditionCode: 1003, isDay: false);
    await tester.pumpAndSettle();

    final semantics = tester.getSemantics(
      find.byKey(const Key('weather_condition_semantics')),
    );
    expect(semantics.label, 'Weather condition: Partly cloudy');
  });

  for (final size in <double>[32, 180]) {
    testWidgets('renders without overflow at size $size', (tester) async {
      await _pumpImage(
        tester,
        conditionCode: 1003,
        isDay: true,
        size: size,
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const Key('weather_condition_image'))),
        Size.square(size),
      );
    });
  }
}

Future<void> _pumpImage(
  WidgetTester tester, {
  required int conditionCode,
  required bool isDay,
  String apiIconUrl = 'https://cdn.weatherapi.com/weather/64x64/day/113.png',
  double size = 96,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: WeatherConditionImage(
            conditionCode: conditionCode,
            isDay: isDay,
            apiIconUrl: apiIconUrl,
            description: 'Partly cloudy',
            size: size,
          ),
        ),
      ),
    ),
  );
}
