import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'dashboard/vendor_dashboard_screen.dart';
import 'bookings/vendor_bookings_screen.dart';
import 'packages/package_management_screen.dart';
import '../chat/chat_list_screen.dart';
import 'profile/vendor_profile_screen.dart';

/// Bottom navigation for the Photographer (vendor) role.
class VendorMainNavScreen extends StatefulWidget {
  const VendorMainNavScreen({super.key});
  @override
  State<VendorMainNavScreen> createState() => _VendorMainNavScreenState();
}

class _VendorMainNavScreenState extends State<VendorMainNavScreen> {
  int _idx = 0;

  final _screens = [
    const VendorDashboardScreen(),
    const VendorBookingsScreen(),
    const PackageManagementScreen(),
    const ChatListScreen(),
    const VendorProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.divider, width: 1)),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', active: _idx == 0, onTap: () => setState(() => _idx = 0)),
                _NavItem(icon: Icons.calendar_today_rounded, label: 'Bookings', active: _idx == 1, onTap: () => setState(() => _idx = 1)),
                _NavItem(icon: Icons.inventory_2_rounded, label: 'Packages', active: _idx == 2, onTap: () => setState(() => _idx = 2)),
                _NavItem(icon: Icons.chat_bubble_outline_rounded, label: 'Messages', active: _idx == 3, onTap: () => setState(() => _idx = 3)),
                _NavItem(icon: Icons.person_outline_rounded, label: 'Profile', active: _idx == 4, onTap: () => setState(() => _idx = 4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary.withOpacity(0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? AppColors.primary : AppColors.grey, size: 22),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, color: active ? AppColors.primary : AppColors.grey, fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
