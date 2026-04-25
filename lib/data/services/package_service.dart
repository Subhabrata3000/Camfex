import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/package.dart';

class PackageService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  Future<List<Package>> getPhotographerPackages(String photographerId) async {
    final response = await _apiClient.dio.get('packages/photographer/$photographerId');
    final List data = response.data['data'] ?? response.data;
    return data.map((json) => Package.fromJson(json)).toList();
  }

  Future<List<Package>> getMyPackages() async {
    try {
      final response = await _apiClient.dio.get('packages/me');
      final List data = response.data['data'] ?? response.data;
      return data.map((json) => Package.fromJson(json)).toList();
    } catch (e) {
      print('getMyPackages error (route may not be deployed yet): $e');
      return [];
    }
  }

  Future<Package> createPackage(Map<String, dynamic> data) async {
    final response = await _apiClient.dio.post('packages', data: data);
    return Package.fromJson(response.data['data'] ?? response.data);
  }

  Future<Package> updatePackage(String id, Map<String, dynamic> data) async {
    final response = await _apiClient.dio.put('packages/$id', data: data);
    return Package.fromJson(response.data['data'] ?? response.data);
  }

  Future<void> deletePackage(String id) async {
    await _apiClient.dio.delete('packages/$id');
  }
}
