import 'package:dio/dio.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _baseUrl = 'https://dummyjson.com';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  /// Đăng nhập
  Future<UserModel> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );

      final loginData = response.data;
      final token = loginData['accessToken'] ?? '';

      try {
        final profile = await getProfile(token);
        return profile;
      } catch (_) {
        return UserModel.fromLoginJson(loginData);
      }
    } on DioException catch (e) {
      if (e.response != null) {
        final msg =
            e.response?.data['message'] ?? 'Đăng nhập thất bại';
        throw Exception(msg);
      }
      throw Exception('Không thể kết nối đến server');
    }
  }

  /// Lấy profile
  Future<UserModel> getProfile(String token) async {
    final response = await _dio.get(
      '/auth/me',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );
    return UserModel.fromProfileJson(response.data, token);
  }

  /// Tạo tài khoản mới
  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required int age,
    required String gender,
    required String phone,
  }) async {
    try {
      final response = await _dio.post(
        '/users/add',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'username': username,
          'email': email,
          'password': password,
          'age': age,
          'gender': gender,
          'phone': phone,
        },
      );

      return response.data;
    } on DioException catch (e) {
      if (e.response != null) {
        final msg =
            e.response?.data['message'] ?? 'Đăng ký thất bại';
        throw Exception(msg);
      }
      throw Exception('Không thể kết nối đến server');
    }
  }
}