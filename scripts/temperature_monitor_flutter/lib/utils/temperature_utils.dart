import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class TemperatureUtils {
  static Color getColor(double temperature) {
    if (temperature < 50) {
      return AppColors.success;
    }

    if (temperature < 70) {
      return AppColors.warning;
    }

    if (temperature < 85) {
      return const Color(0xFFFF8A50);
    }

    return AppColors.danger;
  }

  static String getStatus(double temperature) {
    if (temperature < 50) return 'COOL';

    if (temperature < 70) return 'NORMAL';

    if (temperature < 85) return 'WARM';

    return 'HIGH';
  }

  static String format(double temperature) {
    return '${temperature.toStringAsFixed(1)}°C';
  }
}
