import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/temperature_model.dart';
import '../../utils/temperature_utils.dart';

class SensorList extends StatelessWidget {
  final List<TemperatureModel> sensors;

  const SensorList({super.key, required this.sensors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detected sensors',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 18),

          if (sensors.isEmpty)
            const Text(
              'No sensors available',
              style: TextStyle(color: AppColors.textSecondary),
            ),

          ...sensors.map((sensor) {
            final color = TemperatureUtils.getColor(sensor.temperature);

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Icon(Icons.sensors, color: AppColors.textSecondary, size: 20),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sensor.displayName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          '${sensor.chip} • ${sensor.category} • ${sensor.source}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    TemperatureUtils.format(sensor.temperature),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
