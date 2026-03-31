import 'package:dio/dio.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const String _geoUrl =
      'https://geocoding-api.open-meteo.com/v1';
  static const String _weatherUrl =
      'https://api.open-meteo.com/v1';

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  /// Tìm kiếm thành phố theo tên
  Future<List<CitySearchResult>> searchCity(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      final response = await _dio.get(
        '$_geoUrl/search',
        queryParameters: {
          'name': query,
          'count': 5,
          'language': 'vi',
          'format': 'json',
        },
      );

      final data = response.data;
      if (data['results'] != null) {
        return (data['results'] as List)
            .map((e) => CitySearchResult.fromJson(e))
            .toList();
      }
    } on DioException {
      // ignore
    }
    return [];
  }

  /// Lấy dữ liệu thời tiết hiện tại + 7 ngày
  Future<WeatherData?> getWeather(
    double latitude,
    double longitude,
    String cityName,
    String country,
  ) async {
    try {
      final response = await _dio.get(
        '$_weatherUrl/forecast',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'current':
              'temperature_2m,relative_humidity_2m,'
              'apparent_temperature,weather_code,wind_speed_10m',
          'daily':
              'weather_code,temperature_2m_max,'
              'temperature_2m_min,precipitation_sum,'
              'wind_speed_10m_max,sunrise,sunset',
          'timezone': 'auto',
          'forecast_days': 7,
        },
      );

      return WeatherData.fromJson(
        response.data,
        cityName,
        country,
      );
    } on DioException {
      // ignore
    }
    return null;
  }
}