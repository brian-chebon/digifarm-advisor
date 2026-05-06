class WeatherModel {
  final String id;
  final String county;
  final double tempC;
  final String condition;
  final Map<String, dynamic>? forecastJson;
  final DateTime recordedAt;

  const WeatherModel({
    required this.id,
    required this.county,
    required this.tempC,
    required this.condition,
    this.forecastJson,
    required this.recordedAt,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      id: json['id'] as String,
      county: json['county'] as String,
      tempC: (json['temp_c'] as num).toDouble(),
      condition: json['condition'] as String,
      forecastJson: json['forecast_json'] as Map<String, dynamic>?,
      recordedAt: DateTime.parse(json['recorded_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'county': county,
      'temp_c': tempC,
      'condition': condition,
      'forecast_json': forecastJson,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }
}
