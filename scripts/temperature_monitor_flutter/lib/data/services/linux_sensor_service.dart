import 'dart:io';

import '../models/temperature_model.dart';

class LinuxSensorService {
  static const String hwmonPath = '/sys/class/hwmon';
  static const String thermalPath = '/sys/class/thermal';

  Future<List<TemperatureModel>> getTemperatures() async {
    final sensors = <TemperatureModel>[];

    if (!Platform.isLinux) {
      return sensors;
    }

    await _readHwmon(sensors);
    await _readThermal(sensors);

    return _removeDuplicates(sensors);
  }

  Future<void> _readHwmon(List<TemperatureModel> sensors) async {
    final directory = Directory(hwmonPath);

    if (!await directory.exists()) return;

    try {
      await for (final entity in directory.list(followLinks: true)) {
        if (entity is! Directory) continue;

        final chip = await _readFile('${entity.path}/name');

        final files = await entity.list(followLinks: true).toList();

        for (final file in files) {
          final path = file.path;
          final filename = path.split('/').last;

          if (!RegExp(r'^temp\d+_input$').hasMatch(filename)) {
            continue;
          }

          final rawValue = await _readFile(path);

          if (rawValue == null) continue;

          final value = double.tryParse(rawValue);

          if (value == null) continue;

          final temperature = value / 1000;

          if (temperature < -50 || temperature > 200) {
            continue;
          }

          final sensorNumber = filename
              .replaceAll('temp', '')
              .replaceAll('_input', '');

          final label = await _readFile(
            '${entity.path}/temp${sensorNumber}_label',
          );

          sensors.add(
            TemperatureModel(
              id: '${entity.path}/$filename',
              name: label ?? 'Temperature $sensorNumber',
              chip: chip ?? 'Unknown',
              temperature: temperature,
              source: 'hwmon',
            ),
          );
        }
      }
    } catch (_) {
      // Some sensors may be unavailable.
    }
  }

  Future<void> _readThermal(List<TemperatureModel> sensors) async {
    final directory = Directory(thermalPath);

    if (!await directory.exists()) return;

    try {
      await for (final entity in directory.list(followLinks: true)) {
        if (entity is! Directory) continue;

        final type = entity.path.split('/').last;

        if (!RegExp(r'^thermal_zone\d+$').hasMatch(type)) {
          continue;
        }

        final rawValue = await _readFile('${entity.path}/temp');

        if (rawValue == null) continue;

        final value = double.tryParse(rawValue);

        if (value == null) continue;

        final temperature = value / 1000;

        if (temperature < -50 || temperature > 200) {
          continue;
        }

        final name = await _readFile('${entity.path}/type');

        sensors.add(
          TemperatureModel(
            id: entity.path,
            name: name ?? type,
            chip: 'Thermal Zone',
            temperature: temperature,
            source: 'thermal',
          ),
        );
      }
    } catch (_) {
      // Thermal sensors may be unavailable.
    }
  }

  Future<String?> _readFile(String path) async {
    try {
      final file = File(path);

      if (!await file.exists()) return null;

      return (await file.readAsString()).trim();
    } catch (_) {
      return null;
    }
  }

  List<TemperatureModel> _removeDuplicates(List<TemperatureModel> sensors) {
    final result = <String, TemperatureModel>{};

    for (final sensor in sensors) {
      result[sensor.id] = sensor;
    }

    return result.values.toList();
  }
}
