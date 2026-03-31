class CitySearchResult {
  final String name;
  final double latitude;
  final double longitude;
  final String country;
  final String? admin1;

  CitySearchResult({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
    this.admin1,
  });

  factory CitySearchResult.fromJson(Map<String, dynamic> json) {
    return CitySearchResult(
      name: json['name'] ?? '',
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      country: json['country'] ?? '',
      admin1: json['admin1'],
    );
  }

  String get displayName {
    if (admin1 != null && admin1!.isNotEmpty) {
      return '$name, $admin1, $country';
    }
    return '$name, $country';
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }
}

class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final double windSpeed;
  final int weatherCode;
  final List<DailyForecast> dailyForecasts;

  WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    required this.dailyForecasts,
  });

  factory WeatherData.fromJson(
    Map<String, dynamic> json,
    String cityName,
    String country,
  ) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    List<DailyForecast> forecasts = [];
    final times = daily['time'] as List;
    for (int i = 0; i < times.length; i++) {
      forecasts.add(DailyForecast(
        date: DateTime.parse(times[i].toString()),
        tempMax: _toDouble(daily['temperature_2m_max']?[i]),
        tempMin: _toDouble(daily['temperature_2m_min']?[i]),
        weatherCode: _toInt(daily['weather_code']?[i]),
        precipitation: _toDouble(daily['precipitation_sum']?[i]),
        windSpeedMax: _toDouble(daily['wind_speed_10m_max']?[i]),
        sunrise: daily['sunrise']?[i]?.toString() ?? '',
        sunset: daily['sunset']?[i]?.toString() ?? '',
      ));
    }

    return WeatherData(
      cityName: cityName,
      country: country,
      temperature: _toDouble(current['temperature_2m']),
      apparentTemperature: _toDouble(current['apparent_temperature']),
      humidity: _toInt(current['relative_humidity_2m']),
      windSpeed: _toDouble(current['wind_speed_10m']),
      weatherCode: _toInt(current['weather_code']),
      dailyForecasts: forecasts,
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}

class DailyForecast {
  final DateTime date;
  final double tempMax;
  final double tempMin;
  final int weatherCode;
  final double precipitation;
  final double windSpeedMax;
  final String sunrise;
  final String sunset;

  DailyForecast({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.weatherCode,
    required this.precipitation,
    required this.windSpeedMax,
    required this.sunrise,
    required this.sunset,
  });
}