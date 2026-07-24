import 'package:flutter/material.dart';

import '../../../../app/theme/theme.dart';
import '../../domain/entities/entities.dart';
import 'weather_details.dart';
import 'weather_notice.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    required this.weather,
    required this.noticeTitle,
    required this.noticeMessage,
    required this.noticeStyle,
    super.key,
  });

  final CurrentWeather weather;
  final String noticeTitle;
  final String noticeMessage;
  final WeatherNoticeStyle noticeStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('current_weather_card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: WeatherDetails(weather: weather),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        WeatherNotice(
          title: noticeTitle,
          message: noticeMessage,
          style: noticeStyle,
        ),
      ],
    );
  }
}
