import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final dependencies = await AppDependencies.create(config);

  runApp(
    WeatherApp(
      weatherCubit: dependencies.weatherCubit,
      disposeDependencies: dependencies.dispose,
    ),
  );
}
