import 'package:dio/dio.dart';

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:8000'; // émulateur Android
  // static const String _baseUrl = 'http://localhost:8000'; // iOS simulator

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<Map<String, dynamic>> sendMessage({
    required String userId,
    required String message,
    String mode = 'chat',
  }) async {
    final response = await _dio.post(
      '/chat/',
      data: {'user_id': userId, 'message': message, 'mode': mode},
    );
    return response.data as Map<String, dynamic>;
  }
}
