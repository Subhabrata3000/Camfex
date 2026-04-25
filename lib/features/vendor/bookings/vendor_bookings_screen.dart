import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../data/models/booking.dart';
import '../../../data/services/booking_service.dart';

class VendorBookingsScreen extends StatefulWidget {
  const VendorBookingsScreen({super.key});
  @override
  State<VendorBookingsScreen> createState() => _VendorBookingsScreenState();
}

class _VendorBookingsScreenState extends State<VendorBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final BookingService _bookingService = Get.find<BookingService>();

  var _bookings = <Booking>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _fetchBookings();
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  Future<void> _fetchBookings() async {
    try {
      setState(() => _isLoading = true);
      _bookings = await _bookingService.getMyBookings();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load bookings', snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Booking> get _pending => _bookings.where((b) => b.status == 'pending').toList();
  List<Booking> get _active => _bookings.where((b) => b.status == 'confirmed').toList();
  List<Booking> get _completed => _bookings.where((b) => b.status == 'completed').toList();

  Future<void> _updateStatus(String id, String status) async {
    try {
      await _bookingService.updateBookingStatus(id, status);
      Get.snackbar('Success', 'Booking ${status == 'confirmed' ? 'accepted' : status}!',
        snackPosition: SnackPosition.BOTTOM);
      _fetchBookings();
    } catch (e) {
      String msg = 'Could not update booking.';
      if (e.toString().contains('subscription') || e.toString().contains('Subscription')) {
        msg = 'Subscription Required — Please subscribe to accept bookings.';
      }
      Get.snackbar('Error', msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade800);
    }
  }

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
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'Requests (${_isLoading ? '…' : _pending.length})'),
            Tab(text: 'Active (${_isLoading ? '…' : _active.length})'),
            Tab(text: 'Completed (${_isLoading ? '…' : _completed.length})'),
          ],
        ),
      ),
      body: _isLoading
          ? _buildShimmerList()
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _buildBookingList(_pending, showAcceptReject: true),
                _buildBookingList(_active, showComplete: true),
                _buildBookingList(_completed),
              ],
            ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 5,
      itemBuilder: (_, __) => const ShimmerListItem(),
    );
  }

  Widget _buildBookingList(List<Booking> bookings, {bool showAcceptReject = false, bool showComplete = false}) {
    if (bookings.isEmpty) {
      return const Center(child: Text('No bookings in this category.', style: AppTextStyles.bodyMedium));
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _fetchBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: bookings.length,
        itemBuilder: (_, i) {
          final b = bookings[i];
          return _VendorBookingCard(
            booking: b,
            showAcceptReject: showAcceptReject,
            showComplete: showComplete,
            onAccept: () => _updateStatus(b.id, 'confirmed'),
            onReject: () => _updateStatus(b.id, 'cancelled'),
            onComplete: () => _updateStatus(b.id, 'completed'),
          );
        },
      ),
    );
  }
}

class _VendorBookingCard extends StatelessWidget {
  final Booking booking;
  final bool showAcceptReject;
  final bool showComplete;
  final VoidCallback? onAccept, onReject, onComplete;

  const _VendorBookingCard({
    required this.booking,
    this.showAcceptReject = false,
    this.showComplete = false,
    this.onAccept,
    this.onReject,
    this.onComplete,
  });

  Color get _statusColor {
    switch (booking.status) {
      case 'confirmed': return AppColors.success;
      case 'pending': return AppColors.warning;
      case 'completed': return const Color(0xFF3B82F6);
      default: return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(booking.clientName.isNotEmpty ? booking.clientName : 'Client',
                            style: AppTextStyles.titleMedium),
                          const SizedBox(height: 2),
                          Text(booking.eventType,
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(booking.status.toUpperCase(),
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _statusColor)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Detail(Icons.calendar_today_rounded, '${booking.date.day}/${booking.date.month}/${booking.date.year}'),
                    const SizedBox(width: 20),
                    Expanded(child: _Detail(Icons.location_on_outlined, booking.location)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Detail(Icons.currency_rupee_rounded, booking.amount.toStringAsFixed(0)),
                    if (booking.notes != null && booking.notes!.isNotEmpty)
                      _Detail(Icons.note_outlined, booking.notes!),
                  ],
                ),
              ],
            ),
          ),
          if (showAcceptReject || showComplete) ...[
            const Divider(color: AppColors.divider, height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (showAcceptReject) ...[
                    Expanded(
                      child: _ActionBtn(label: 'ACCEPT', color: AppColors.success, onTap: onAccept),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionBtn(label: 'REJECT', color: AppColors.error, onTap: onReject, isOutlined: true),
                    ),
                  ],
                  if (showComplete)
                    Expanded(
                      child: _ActionBtn(label: 'MARK COMPLETE', color: AppColors.primary, onTap: onComplete),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Detail(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.grey, size: 13),
        const SizedBox(width: 5),
        Flexible(child: Text(text, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12), overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool isOutlined;
  const _ActionBtn({required this.label, required this.color, this.onTap, this.isOutlined = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Center(
          child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isOutlined ? color : Colors.white, letterSpacing: 0.5)),
        ),
      ),
    );
  }
}
