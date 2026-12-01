import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/models/temperature_model.dart';
import '../../data/services/linux_sensor_service.dart';

class TemperatureController extends ChangeNotifier {
  final LinuxSensorService _service = LinuxSensorService();

  List<TemperatureModel> sensors = [];

  final List<double> history = [];

  Timer? _timer;

  bool isLoading = true;
  bool isRefreshing = false;

  String? error;

  DateTime? lastUpdate;

  static const int maxHistory = 30;

  double get maxTemperature {
    if (sensors.isEmpty) return 0;

    return sensors
        .map((sensor) => sensor.temperature)
        .reduce((a, b) => a > b ? a : b);
  }

  double get cpuTemperature {
    final values = sensors
        .where((sensor) => sensor.category == 'CPU')
        .map((sensor) => sensor.temperature)
        .toList();

    if (values.isEmpty) return 0;

    return values.reduce((a, b) => a > b ? a : b);
  }

  double get gpuTemperature {
    final values = sensors
        .where((sensor) => sensor.category == 'GPU')
        .map((sensor) => sensor.temperature)
        .toList();

    if (values.isEmpty) return 0;

    return values.reduce((a, b) => a > b ? a : b);
  }

  int get sensorCount => sensors.length;

  Future<void> initialize() async {
    await refresh();

    _timer = Timer.periodic(const Duration(seconds: 2), (_) => refresh());
  }

  Future<void> refresh() async {
    if (isRefreshing) return;

    isRefreshing = true;

    try {
      final result = await _service.getTemperatures();

      sensors = result;

      if (sensors.isNotEmpty) {
        history.add(maxTemperature);

        if (history.length > maxHistory) {
          history.removeAt(0);
        }
      }

      error = sensors.isEmpty ? 'No temperature sensors detected' : null;

      lastUpdate = DateTime.now();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      isRefreshing = false;

      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }
}
