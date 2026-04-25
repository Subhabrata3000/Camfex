import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/category.dart';

class CategoryService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<Category>> getCategories() async {
    final response = await _apiClient.dio.get('categories');
    final List data = response.data['data'] ?? response.data;
    return data.map((json) => Category.fromJson(json)).toList();
  }

  Future<List<Category>> getMyCustomCategories() async {
    try {
      final response = await _apiClient.dio.get('categories/me/custom');
      final List data = response.data['data'] ?? response.data;
      return data.map((json) => Category.fromJson(json)).toList();
    } catch (e) {
      print('Error in getMyCustomCategories: $e');
      return [];
    }
  }

  Future<Category> createCategory(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post('categories', data: data);
      return Category.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      print('Error in createCategory: $e');
      throw Exception('Failed to create category. Please try again later.');
    }
  }
}
