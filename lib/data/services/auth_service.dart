import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/user.dart';

class AuthService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiClient.dio.post('auth/login', data: {
      'email': email,
      'password': password,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password, {
    String role = 'user',
  }) async {
    final response = await _apiClient.dio.post('auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    });
    return response.data;
  }

  Future<User> getMe() async {
    final response = await _apiClient.dio.get('auth/me');
    return User.fromJson(response.data['data'] ?? response.data);
  }
}
