import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/subscription.dart';

class SubscriptionService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  /// Fetch available subscription plans
  Future<List<SubscriptionPlan>> getPlans() async {
    final response = await _apiClient.dio.get('subscriptions/plans');
    final List data = response.data['data'] ?? response.data;
    return data.map((json) => SubscriptionPlan.fromJson(json)).toList();
  }

  /// Fetch current user's subscription status
  Future<UserSubscription?> getMySubscription() async {
    try {
      final response = await _apiClient.dio.get('subscriptions/me');
      final data = response.data['data'] ?? response.data;
      if (data != null && data is Map<String, dynamic>) {
        return UserSubscription.fromJson(data);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Purchase a subscription plan
  Future<Map<String, dynamic>> purchasePlan(String planId) async {
    try {
      final response = await _apiClient.dio.post('subscriptions/purchase', data: {
        'planId': planId,
      });
      return response.data;
    } catch (e) {
      print('Error in purchasePlan: $e');
      throw Exception('Failed to purchase subscription. Please try again later.');
    }
  }
}
