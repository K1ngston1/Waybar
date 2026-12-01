import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:temperature_monitor_flutter/%20presentation/screens/dashboard_screen.dart';

import 'core/theme/app_theme.dart';
import 'data/services/linux_sensor_service.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // Waybar JSON mode
  if (args.contains('--waybar')) {
    await runWaybarMode();
    return;
  }

  // Flutter Desktop mode
  runApp(const TemperatureMonitorApp());
}

Future<void> runWaybarMode() async {
  final service = LinuxSensorService();

  try {
    final sensors = await service.getTemperatures();

    if (sensors.isEmpty) {
      print(
        jsonEncode({
          'text': 'N/A',
          'tooltip': 'No temperature sensors detected',
          'class': 'unavailable',
        }),
      );

      return;
    }

    final maxTemperature = sensors
        .map((sensor) => sensor.temperature)
        .reduce((a, b) => a > b ? a : b);

    final status = maxTemperature < 50
        ? 'cool'
        : maxTemperature < 70
        ? 'normal'
        : maxTemperature < 85
        ? 'warm'
        : 'hot';

    final sensorInfo = sensors
        .map((sensor) {
          return '${sensor.displayName}: '
              '${sensor.temperature.toStringAsFixed(1)}°C';
        })
        .join('\n');

    print(
      jsonEncode({
        'text': '${maxTemperature.toStringAsFixed(1)}°C',
        'tooltip': sensorInfo,
        'class': status,
      }),
    );
  } catch (e) {
    print(
      jsonEncode({'text': 'ERR', 'tooltip': e.toString(), 'class': 'error'}),
    );
  }
}

class TemperatureMonitorApp extends StatelessWidget {
  const TemperatureMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Temperature Monitor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DashboardScreen(),
    );
  }
}
