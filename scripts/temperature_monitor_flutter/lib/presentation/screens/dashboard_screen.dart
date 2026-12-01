import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../controllers/temperature_controller.dart';
import '../widgets/temperature_card.dart';
import '../widgets/temperature_chart.dart';
import '../widgets/sensor_list.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final TemperatureController controller;

  @override
  void initState() {
    super.initState();

    controller = TemperatureController();

    controller.addListener(_update);

    controller.initialize();
  }

  void _update() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    controller.removeListener(_update);
    controller.dispose();

    super.dispose();
  }

  String get lastUpdate {
    final time = controller.lastUpdate;

    if (time == null) return 'Waiting...';

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}:'
        '${time.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 850;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1300),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),

                  const SizedBox(height: 30),

                  if (controller.error != null) _buildError(),

                  if (controller.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(50),
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else ...[
                    _buildOverview(),

                    const SizedBox(height: 24),

                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 750) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: TemperatureChart(
                                  values: controller.history,
                                ),
                              ),

                              const SizedBox(width: 20),

                              Expanded(child: _buildSystemInfo()),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            TemperatureChart(values: controller.history),

                            const SizedBox(height: 20),

                            _buildSystemInfo(),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    SensorList(sensors: controller.sensors),
                  ],

                  const SizedBox(height: 30),

                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.thermostat,
            color: AppColors.primary,
            size: 28,
          ),
        ),

        const SizedBox(width: 15),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Temperature Monitor',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 5),

              Text(
                'Linux hardware monitoring',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ],
          ),
        ),

        IconButton(
          onPressed: controller.refresh,
          tooltip: 'Refresh sensors',
          icon: const Icon(Icons.refresh, color: AppColors.primary),
        ),
      ],
    );
  }

  Widget _buildOverview() {
    final cards = [
      TemperatureCard(
        title: 'CPU Temperature',
        temperature: controller.cpuTemperature,
        icon: Icons.memory,
        description:
            controller.sensors.any((sensor) => sensor.category == 'CPU')
            ? 'Processor temperature'
            : 'Sensor unavailable',
      ),

      TemperatureCard(
        title: 'GPU Temperature',
        temperature: controller.gpuTemperature,
        icon: Icons.developer_board,
        description:
            controller.sensors.any((sensor) => sensor.category == 'GPU')
            ? 'Graphics temperature'
            : 'Sensor unavailable',
      ),

      TemperatureCard(
        title: 'System Maximum',
        temperature: controller.maxTemperature,
        icon: Icons.device_thermostat,
        description: 'Highest detected sensor',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 850 ? 3 : 1;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: columns == 3 ? 1.65 : 2.1,
          children: cards,
        );
      },
    );
  }

  Widget _buildSystemInfo() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System information',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 22),

          _infoRow('Platform', 'Linux', Icons.computer),

          _infoRow('Sensors', '${controller.sensorCount}', Icons.sensors),

          _infoRow('Update interval', '2 seconds', Icons.update),

          _infoRow(
            'Monitoring',
            'Active',
            Icons.circle,
            valueColor: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String title,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.textSecondary),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),

          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Text(
        controller.error!,
        style: const TextStyle(color: AppColors.danger),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'TEMPERATURE MONITOR / v1.0.0',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            letterSpacing: 1.2,
          ),
        ),

        Text(
          'Last update: $lastUpdate',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}
