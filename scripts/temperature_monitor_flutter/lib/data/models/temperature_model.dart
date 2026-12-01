class TemperatureModel {
  final String id;
  final String name;
  final String chip;
  final double temperature;
  final String source;

  const TemperatureModel({
    required this.id,
    required this.name,
    required this.chip,
    required this.temperature,
    required this.source,
  });

  String get displayName {
    if (name.isNotEmpty) return name;
    return chip;
  }

  String get category {
    final value = '$name $chip'.toLowerCase();

    if (value.contains('gpu') ||
        value.contains('amdgpu') ||
        value.contains('nvidia') ||
        value.contains('radeon')) {
      return 'GPU';
    }

    if (value.contains('cpu') ||
        value.contains('k10temp') ||
        value.contains('coretemp') ||
        value.contains('zenpower') ||
        value.contains('package')) {
      return 'CPU';
    }

    return 'OTHER';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': displayName,
      'chip': chip,
      'temperature': temperature,
      'unit': '°C',
      'category': category,
      'source': source,
    };
  }
}
