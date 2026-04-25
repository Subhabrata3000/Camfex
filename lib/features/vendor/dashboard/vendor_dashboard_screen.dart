import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gold_button.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../data/models/booking.dart';
import '../../../data/services/booking_service.dart';
import '../../../features/auth/auth_controller.dart';
import '../subscription/subscription_screen.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});
  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  final BookingService _bookingService = Get.find<BookingService>();
  final AuthController _authCtrl = Get.find<AuthController>();

  var _bookings = <Booking>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);
      _bookings = await _bookingService.getMyBookings();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load dashboard data',
        snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int get _pendingCount => _bookings.where((b) => b.status == 'pending').length;
  int get _activeCount => _bookings.where((b) => b.status == 'confirmed').length;
  int get _completedCount => _bookings.where((b) => b.status == 'completed').length;
  double get _totalEarnings => _bookings
      .where((b) => b.status == 'completed')
      .fold(0.0, (sum, b) => sum + b.amount);

  @override
  Widget build(BuildContext context) {
    final user = _authCtrl.currentUser.value;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Header ──
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 60, 22, 28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF7C3AED),
                      const Color(0xFF5B21B6),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Welcome back,',
                              style: TextStyle(color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(user?.name ?? 'Photographer',
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 24, fontWeight: FontWeight.w700,
                                    color: Colors.white, letterSpacing: -0.5)),
                                const SizedBox(width: 8),
                                Obx(() {
                                  final p = _authCtrl.currentPhotographer.value;
                                  if (p?.isVerified ?? false) {
                                    return Icon(Icons.verified_rounded, color: AppColors.gold, size: 20);
                                  }
                                  return const SizedBox.shrink();
                                }),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Stats row
                    Row(
                      children: [
                        _StatCard(label: 'Pending', value: '$_pendingCount', icon: Icons.hourglass_top_rounded, color: AppColors.warning),
                        const SizedBox(width: 12),
                        _StatCard(label: 'Active', value: '$_activeCount', icon: Icons.check_circle_outline_rounded, color: AppColors.success),
                        const SizedBox(width: 12),
                        _StatCard(label: 'Done', value: '$_completedCount', icon: Icons.done_all_rounded, color: Colors.white),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Earnings Card ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.divider),
                        boxShadow: [
                          BoxShadow(color: AppColors.primary.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52, height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Earnings', style: TextStyle(fontSize: 12, color: AppColors.grey, fontWeight: FontWeight.w500)),
                                const SizedBox(height: 4),
                                Text('₹${_totalEarnings.toStringAsFixed(0)}',
                                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.white, letterSpacing: -0.5)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Get.to(() => const SubscriptionScreen()),
                            child: Obx(() {
                              final p = _authCtrl.currentPhotographer.value;
                              final hasSub = p?.subscriptionId != null && p!.subscriptionId!.isNotEmpty;
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: hasSub 
                                        ? [AppColors.success.withOpacity(0.8), AppColors.success]
                                        : [AppColors.primaryLight, AppColors.primary]
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(hasSub ? 'Active Plan' : 'Subscribe', 
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickManagementCard(
                            title: 'Packages',
                            subtitle: 'Service Pricing',
                            icon: Icons.inventory_2_outlined,
                            onTap: () => Get.toNamed('/vendor-packages'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickManagementCard(
                            title: 'Categories',
                            subtitle: 'Your Niches',
                            icon: Icons.style_outlined,
                            onTap: () => Get.toNamed('/vendor-categories'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Recent Requests ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Requests', style: AppTextStyles.titleLarge),
                    Text('${_bookings.length} total', style: AppTextStyles.bodyMedium),
                  ],
                ),
              ),
            ),

            if (_isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ShimmerListItem(),
                    childCount: 4,
                  ),
                ),
              )
            else if (_bookings.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: Text('No bookings yet. Share your profile to get started!', style: AppTextStyles.bodyMedium, textAlign: TextAlign.center)),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _BookingRequestCard(booking: _bookings[i], onRefresh: _loadData),
                    childCount: _bookings.length > 5 ? 5 : _bookings.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.70), fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _BookingRequestCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onRefresh;
  const _BookingRequestCard({required this.booking, required this.onRefresh});

  Color get _statusColor {
    switch (booking.status) {
      case 'confirmed': return AppColors.success;
      case 'pending': return AppColors.warning;
      case 'completed': return const Color(0xFF3B82F6);
      case 'cancelled': return AppColors.error;
      default: return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.clientName.isNotEmpty ? booking.clientName : 'Client',
                      style: AppTextStyles.titleMedium.copyWith(fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(booking.eventType, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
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
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.grey),
              const SizedBox(width: 5),
              Text('${booking.date.day}/${booking.date.month}/${booking.date.year}',
                style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
              const SizedBox(width: 16),
              Icon(Icons.location_on_outlined, size: 13, color: AppColors.grey),
              const SizedBox(width: 5),
              Expanded(child: Text(booking.location, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12), overflow: TextOverflow.ellipsis)),
              Text('₹${booking.amount.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ],
          ),
          if (booking.status == 'pending') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    label: 'Accept', color: AppColors.success,
                    onTap: () async {
                      try {
                        await Get.find<BookingService>().updateBookingStatus(booking.id, 'confirmed');
                        Get.snackbar('Success', 'Booking accepted!', snackPosition: SnackPosition.BOTTOM);
                        onRefresh();
                      } catch (e) {
                        Get.snackbar('Error', 'Could not accept booking. Check subscription.',
                          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade50, colorText: Colors.red.shade800);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionButton(
                    label: 'Reject', color: AppColors.error, isOutlined: true,
                    onTap: () async {
                      try {
                        await Get.find<BookingService>().updateBookingStatus(booking.id, 'cancelled');
                        Get.snackbar('Done', 'Booking rejected', snackPosition: SnackPosition.BOTTOM);
                        onRefresh();
                      } catch (e) {
                        Get.snackbar('Error', 'Could not reject booking', snackPosition: SnackPosition.BOTTOM);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
class _QuickManagementCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickManagementCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
            Text(subtitle, style: TextStyle(color: AppColors.grey.withOpacity(0.7), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool isOutlined;
  const _ActionButton({required this.label, required this.color, required this.onTap, this.isOutlined = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Center(
          child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isOutlined ? color : Colors.white)),
        ),
      ),
    );
  }
}
