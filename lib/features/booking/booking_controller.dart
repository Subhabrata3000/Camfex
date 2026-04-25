import 'package:get/get.dart';
import '../../data/models/booking.dart';
import '../../data/services/booking_service.dart';

class BookingController extends GetxController {
  final BookingService _bookingService = Get.find<BookingService>();

  var myBookings = <Booking>[].obs;
  var isLoading = false.obs;
  var isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyBookings();
  }

  Future<void> fetchMyBookings() async {
    try {
      isLoading.value = true;
      myBookings.value = await _bookingService.getMyBookings();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load bookings', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createBooking(Map<String, dynamic> bookingData) async {
    try {
      isSubmitting.value = true;
      final newBooking = await _bookingService.createBooking(bookingData);
      myBookings.add(newBooking);
      return true;
    } catch (e) {
      print('BookingController createBooking error: $e');
      Get.snackbar('Booking Failed', 'There was an issue processing your booking.',
        snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> submitReview(String bookingId, double rating, String comment) async {
    try {
      isSubmitting.value = true;
      await _bookingService.submitReview(bookingId, {
        'rating': rating,
        'comment': comment,
      });
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to submit review', snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  List<Booking> get upcomingBookings => 
      myBookings.where((b) => b.status == 'confirmed' || b.status == 'pending').toList();
      
  List<Booking> get completedBookings => 
      myBookings.where((b) => b.status == 'completed').toList();

  List<Booking> get cancelledBookings =>
      myBookings.where((b) => b.status == 'cancelled').toList();
}
