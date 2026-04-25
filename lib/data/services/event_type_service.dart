import 'package:get/get.dart';
import '../../core/network/api_client.dart';

class EventTypeService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  /// Fetch event types from backend with hardcoded fallback
  /// if the route is not yet deployed (404).
  Future<List<String>> getEventTypes() async {
    try {
      final response = await _apiClient.dio.get('event-types');
      final List data = response.data['data'] ?? response.data;
      return data.map((e) => e['name']?.toString() ?? e.toString()).toList();
    } catch (e) {
      print('Error in getEventTypes (using fallback list): $e');
      return ['Wedding', 'Birthday', 'Corporate', 'Portrait', 'Other'];
    }
  }
}
