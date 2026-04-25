import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/booking.dart';

class BookingService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  /// Fetch bookings — context-aware: returns user bookings or photographer bookings
  /// based on the authenticated user's role.
  Future<List<Booking>> getMyBookings() async {
    final response = await _apiClient.dio.get('bookings');
    final List data = response.data['data'] ?? response.data;
    return data.map((json) => Booking.fromJson(json)).toList();
  }

  /// Create a new booking (client side)
  Future<Booking> createBooking(Map<String, dynamic> bookingData) async {
    try {
      final response = await _apiClient.dio.post('bookings', data: bookingData);
      return Booking.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      if (e is DioException) {
        print('CREATE BOOKING ERROR: ${e.response?.statusCode} - ${e.response?.data}');
      }
      rethrow;
    }
  }

  /// Update booking status (vendor side: accept, reject, complete)
  Future<Booking> updateBookingStatus(String bookingId, String status) async {
    try {
      final response = await _apiClient.dio.put('bookings/$bookingId', data: {
        'status': status,
      });
      return Booking.fromJson(response.data['data'] ?? response.data);
    } catch (e) {
      print('Error in updateBookingStatus: $e');
      throw Exception('Failed to update booking status. Please try again later.');
    }
  }

  /// Submit a review for a completed booking (client side)
  Future<Map<String, dynamic>> submitReview(
    String bookingId,
    Map<String, dynamic> reviewData,
  ) async {
    try {
      final response = await _apiClient.dio.post(
        'bookings/$bookingId/reviews',
        data: reviewData,
      );
      return response.data;
    } catch (e) {
      print('Error in submitReview: $e');
      throw Exception('Failed to submit review. Please try again later.');
    }
  }
}
