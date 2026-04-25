import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/gold_button.dart';

import 'booking_tracking_screen.dart';
import 'rating_review_screen.dart';
import 'booking_controller.dart';
import '../../data/models/booking.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final BookingController _bookingCtrl = Get.put(BookingController());

  @override
  void initState() { super.initState(); _tabCtrl = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('My Bookings', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [Tab(text: 'Upcoming'), Tab(text: 'Completed'), Tab(text: 'Cancelled')],
        ),
      ),
      body: Obx(() {
        if (_bookingCtrl.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.gold));
        }

        return RefreshIndicator(
          color: AppColors.gold,
          onRefresh: () => _bookingCtrl.fetchMyBookings(),
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _BookingList(bookings: _bookingCtrl.upcomingBookings, onTrack: (b) => Get.to(() => BookingTrackingScreen(booking: b))),
              _BookingList(bookings: _bookingCtrl.completedBookings, showReview: true, onReview: (b) => Get.to(() => RatingReviewScreen(booking: b))),
              _BookingList(bookings: _bookingCtrl.cancelledBookings),
            ],
          ),
        );
      }),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<Booking> bookings;
  final bool showReview;
  final Function(Booking)? onTrack;
  final Function(Booking)? onReview;
  const _BookingList({required this.bookings, this.showReview = false, this.onTrack, this.onReview});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) return const Center(child: Text('No bookings yet', style: AppTextStyles.bodyMedium));
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      itemBuilder: (_, i) {
        final b = bookings[i];
        final statusColor = b.status == 'confirmed' ? AppColors.success : b.status == 'pending' ? AppColors.gold : AppColors.error;
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.divider)),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: NetworkImageWithFallback(url: b.photographerAvatar, width: 56, height: 56, fit: BoxFit.cover)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.photographerName, style: AppTextStyles.titleMedium),
                        Text(b.eventType, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gold)),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                        child: Text(b.status.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor)),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      _BookingDetail(icon: Icons.calendar_today_rounded, text: '${b.date.day}/${b.date.month}/${b.date.year}'),
                      const SizedBox(width: 20),
                      _BookingDetail(icon: Icons.location_on_outlined, text: b.location),
                    ]),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      _BookingDetail(icon: Icons.currency_rupee_rounded, text: b.amount.toStringAsFixed(0)),
                    ]),
                  ],
                ),
              ),
              const Divider(color: AppColors.divider, height: 1),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  if (!showReview) ...[
                    Expanded(child: GoldButton(label: 'TRACK', onTap: () => onTrack?.call(b))),
                    const SizedBox(width: 12),
                    Expanded(child: GoldButton(label: 'MESSAGE', isOutlined: true, onTap: () {})),
                  ] else ...[
                    Expanded(child: GoldButton(label: 'VIEW PORTFOLIO', onTap: () => Get.snackbar('Instagram', 'View portfolio on Instagram', snackPosition: SnackPosition.BOTTOM))),
                    const SizedBox(width: 12),
                    Expanded(child: GoldButton(label: 'REVIEW', isOutlined: true, onTap: () => onReview?.call(b))),
                  ],
                ]),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookingDetail extends StatelessWidget {
  final IconData icon;
  final String text;
  const _BookingDetail({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: AppColors.grey, size: 14),
      const SizedBox(width: 5),
      Text(text, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
    ]);
  }
}
