import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/gold_button.dart';
import '../auth/login_screen.dart';
import '../notifications/notifications_screen.dart';
import 'profile_controller.dart';
import '../../data/models/user.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController _profileCtrl = Get.put(ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A1408), AppColors.background],
                ),
              ),
              child: Obx(() {
                final User? user = _profileCtrl.user;
                return Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 96, height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.gold, width: 2.5),
                            boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.3), blurRadius: 20, spreadRadius: 2)],
                          ),
                          child: ClipOval(child: NetworkImageWithFallback(url: user?.avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200', fit: BoxFit.cover)),
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                            child: const Icon(Icons.edit_rounded, color: AppColors.background, size: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(user?.name ?? 'Loading...', style: AppTextStyles.displayMedium),
                    const SizedBox(height: 4),
                    Text(user?.email ?? '---', style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 12),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.location_on_rounded, color: AppColors.gold, size: 14),
                      const SizedBox(width: 4),
                      const Text('Kolkata, West Bengal', style: AppTextStyles.bodyMedium),
                    ]),
                  ],
                );
              }),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Account', style: AppTextStyles.labelGold),
                  const SizedBox(height: 12),
                  _ProfileSection(items: [
                    _ProfileItem(icon: Icons.person_outline_rounded, label: 'Edit Profile', onTap: () {}),
                    _ProfileItem(icon: Icons.lock_outline_rounded, label: 'Change Password', onTap: () {}),
                    _ProfileItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () => Get.to(() => const NotificationsScreen())),
                    _ProfileItem(icon: Icons.location_on_outlined, label: 'Saved Addresses', onTap: () {}),
                  ]),
                  
                  const SizedBox(height: 28),
                  GoldButton(
                    label: 'LOG OUT',
                    isOutlined: true,
                    onTap: () {
                      _profileCtrl.logout();
                    },
                  ),
                  const SizedBox(height: 16),
                  const Center(child: Text('Camfex v1.0.0', style: AppTextStyles.bodyMedium)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final List<_ProfileItem> items;
  const _ProfileSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.cardBg, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.divider)),
      child: Column(
        children: items.asMap().entries.map((e) {
          final isLast = e.key == items.length - 1;
          final item = e.value;
          return Column(children: [
            GestureDetector(
              onTap: item.onTap,
              child: Container(
                color: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Row(children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(10)), child: Icon(item.icon, color: AppColors.gold, size: 18)),
                  const SizedBox(width: 14),
                  Expanded(child: Text(item.label, style: AppTextStyles.titleMedium.copyWith(fontSize: 15))),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.grey, size: 20),
                ]),
              ),
            ),
            if (!isLast) const Divider(color: AppColors.divider, height: 1, indent: 56),
          ]);
        }).toList(),
      ),
    );
  }
}

class _ProfileItem {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _ProfileItem({required this.icon, required this.label, this.onTap});
}
