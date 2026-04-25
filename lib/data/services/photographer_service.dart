import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/photographer.dart';
import '../models/paginated_result.dart';

class PhotographerService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  /// Fetches photographers with optional filtering and pagination.
  /// Returns a [PaginatedResult] so callers can determine if more pages exist.
  Future<PaginatedResult<Photographer>> getPhotographers({
    String? search,
    String? category,
    String? location,
    double? priceMax,
    double? ratingMin,
    int page = 1,
    int limit = 10,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (location != null && location.isNotEmpty) queryParams['location'] = location;
    if (priceMax != null && priceMax < 20000) queryParams['priceMax'] = priceMax;
    if (ratingMin != null && ratingMin > 0) queryParams['ratingMin'] = ratingMin;

    try {
      final response = await _apiClient.dio.get('photographers', queryParameters: queryParams);

      dynamic rawData = response.data['data'] ?? response.data;

      List? dataList;
      int total = 0;

      if (rawData is List) {
        dataList = rawData;
        total = dataList.length;
      } else if (rawData is Map) {
        dataList = rawData['photographers'] ?? rawData['results'] ?? rawData['docs'];
        total = rawData['total'] ?? rawData['totalResults'] ?? rawData['count'] ?? dataList?.length ?? 0;
      }

      if (dataList == null) {
        return PaginatedResult(items: [], total: 0, page: page, limit: limit);
      }

      final items = dataList.map((json) {
        try {
          return Photographer.fromJson(json as Map<String, dynamic>);
        } catch (e) {
          print('Error parsing photographer: $e');
          return null;
        }
      }).whereType<Photographer>().toList();

      return PaginatedResult(items: items, total: total, page: page, limit: limit);
    } catch (e) {
      print('getPhotographers API error: $e');
      rethrow;
    }
  }

  Future<Photographer> getPhotographer(String id) async {
    try {
      final response = await _apiClient.dio.get('photographers/$id');
      return Photographer.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      print('Error in getPhotographer: $e');
      throw Exception('Failed to load photographer profile. Please try again later.');
    }
  }

  /// Fetch the current photographer's own profile (vendor context)
  Future<Photographer> getMyProfile() async {
    final response = await _apiClient.dio.get('photographers/me/profile');
    return Photographer.fromJson(response.data['data'] ?? response.data);
  }

  /// Create or update the photographer's profile
  Future<Photographer> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.put('photographers/profile', data: data);
      return Photographer.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      print('Error in updateProfile: $e');
      throw Exception('Failed to update profile. Please try again later.');
    }
  }

  /// Link Instagram account
  Future<Map<String, dynamic>> linkInstagram(String accessToken) async {
    final response = await _apiClient.dio.post('photographers/instagram', data: {
      'accessToken': accessToken,
    });
    return response.data;
  }

  /// Fetch Instagram widget data with pagination support
  Future<List<dynamic>> getInstagramFeed(String id, {int page = 1, int limit = 12}) async {
    final response = await _apiClient.dio.get(
      'photographers/$id/instagram',
      queryParameters: {'page': page, 'limit': limit},
    );
    return response.data['data'] ?? [];
  }
}
