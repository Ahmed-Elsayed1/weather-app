import 'dart:io';

const _minimumAggregateCoverage = 90.0;
const _minimumCriticalCoverage = 80.0;

const _criticalFiles = <String>[
  'lib/app/app.dart',
  'lib/features/weather/data/data_sources/weather_local_data_source.dart',
  'lib/features/weather/data/data_sources/weather_remote_data_source.dart',
  'lib/features/weather/data/repositories/weather_repository_impl.dart',
  'lib/features/weather/presentation/cubit/weather_cubit.dart',
  'lib/features/weather/presentation/pages/weather_page.dart',
];

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln(
      'Usage: dart run tool/verify_coverage.dart coverage/lcov.info',
    );
    exitCode = 64;
    return;
  }

  final coverageFile = File(arguments.single);
  if (!coverageFile.existsSync()) {
    stderr.writeln('Coverage file not found: ${coverageFile.path}');
    exitCode = 66;
    return;
  }

  final coverage = _readCoverage(coverageFile);
  final included = coverage.entries.where(
    (entry) => !_isExcluded(entry.key),
  );
  final foundLines = included.fold<int>(
    0,
    (total, entry) => total + entry.value.found,
  );
  final hitLines = included.fold<int>(
    0,
    (total, entry) => total + entry.value.hit,
  );
  final aggregate = _percentage(hitLines, foundLines);
  final failures = <String>[];

  if (aggregate < _minimumAggregateCoverage) {
    failures.add(
      'Aggregate coverage is ${aggregate.toStringAsFixed(1)}%; '
      'required: ${_minimumAggregateCoverage.toStringAsFixed(1)}%.',
    );
  }

  for (final path in _criticalFiles) {
    final fileCoverage = coverage[path];
    if (fileCoverage == null || fileCoverage.found == 0) {
      failures.add('Critical file is missing from coverage: $path');
      continue;
    }
    final percentage = _percentage(fileCoverage.hit, fileCoverage.found);
    if (percentage < _minimumCriticalCoverage) {
      failures.add(
        '$path is ${percentage.toStringAsFixed(1)}%; '
        'required: ${_minimumCriticalCoverage.toStringAsFixed(1)}%.',
      );
    }
  }

  stdout.writeln(
    'Aggregate coverage: $hitLines/$foundLines '
    '(${aggregate.toStringAsFixed(1)}%)',
  );
  if (failures.isEmpty) {
    stdout.writeln('Coverage gate passed.');
    return;
  }

  for (final failure in failures) {
    stderr.writeln(failure);
  }
  exitCode = 1;
}

Map<String, _FileCoverage> _readCoverage(File file) {
  final coverage = <String, _FileCoverage>{};
  String? currentPath;

  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      currentPath = _normalizeSourcePath(line.substring(3));
      coverage.putIfAbsent(currentPath, _FileCoverage.new);
      continue;
    }
    if (!line.startsWith('DA:') || currentPath == null) {
      continue;
    }

    final values = line.substring(3).split(',');
    if (values.length < 2) {
      continue;
    }
    final hits = int.tryParse(values[1]);
    if (hits == null) {
      continue;
    }

    final fileCoverage = coverage[currentPath];
    if (fileCoverage == null) {
      continue;
    }
    fileCoverage.found++;
    if (hits > 0) {
      fileCoverage.hit++;
    }
  }

  return coverage;
}

String _normalizeSourcePath(String value) {
  final normalized = value.replaceAll(r'\', '/');
  final libIndex = normalized.lastIndexOf('/lib/');
  if (libIndex >= 0) {
    return normalized.substring(libIndex + 1);
  }
  return normalized.startsWith('lib/') ? normalized : value;
}

bool _isExcluded(String path) {
  return path.startsWith('lib/l10n/generated/') ||
      path.endsWith('.g.dart') ||
      path == 'lib/main.dart' ||
      path == 'lib/core/config/app_dependencies.dart';
}

double _percentage(int hit, int found) {
  return found == 0 ? 0 : hit * 100 / found;
}

final class _FileCoverage {
  int found = 0;
  int hit = 0;
}
