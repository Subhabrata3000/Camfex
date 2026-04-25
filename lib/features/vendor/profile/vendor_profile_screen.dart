import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gold_button.dart';
import '../../../core/widgets/input_field.dart';
import '../../../data/models/photographer.dart';
import '../../../data/services/photographer_service.dart';
import '../../../features/auth/auth_controller.dart';
import '../subscription/subscription_screen.dart';

class VendorProfileScreen extends StatefulWidget {
  const VendorProfileScreen({super.key});
  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  final PhotographerService _photographerService = Get.find<PhotographerService>();
  final AuthController _authCtrl = Get.find<AuthController>();

  Photographer? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  final _bioCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _pricingCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _portfolioUrlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      setState(() => _isLoading = true);
      _profile = await _photographerService.getMyProfile();
      _bioCtrl.text = _profile?.bio ?? '';
      _locationCtrl.text = _profile?.location ?? '';
      _pricingCtrl.text = _profile?.pricePerHour.toStringAsFixed(0) ?? '';
      _experienceCtrl.text = _profile?.experience ?? '';
    } catch (e) {
      // Profile may not exist yet for a new photographer
      print('Profile load error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    try {
      setState(() => _isSaving = true);
      final updated = await _photographerService.updateProfile({
        'bio': _bioCtrl.text.trim(),
        'location': _locationCtrl.text.trim(),
        'pricing': double.tryParse(_pricingCtrl.text.trim()) ?? 0,
        'experience': _experienceCtrl.text.trim(),
        if (_profile?.portfolio != null) 'portfolio': _profile!.portfolio,
      });
      _profile = updated;
      Get.snackbar('Saved', 'Profile updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success.withOpacity(0.1),
        colorText: AppColors.success);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save profile',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade800);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _addPortfolioUrl() {
    final url = _portfolioUrlCtrl.text.trim();
    if (url.isEmpty) return;
    setState(() {
      final currentPortfolio = _profile?.portfolio.toList() ?? [];
      currentPortfolio.add(url);
      _profile = Photographer(
        id: _profile?.id ?? '',
        name: _profile?.name ?? '',
        specialty: _profile?.specialty ?? '',
        location: _profile?.location ?? '',
        bio: _profile?.bio ?? '',
        avatar: _profile?.avatar ?? '',
        rating: _profile?.rating ?? 0,
        pricePerHour: _profile?.pricePerHour ?? 0,
        reviewCount: _profile?.reviewCount ?? 0,
        bookingCount: _profile?.bookingCount ?? 0,
        portfolio: currentPortfolio,
        tags: _profile?.tags ?? [],
      );
      _portfolioUrlCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('My Profile', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => _authCtrl.logout(),
            child: const Text('Logout', style: TextStyle(color: AppColors.error, fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar & name
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 90, height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 2.5),
                            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 20, spreadRadius: 2)],
                            image: DecorationImage(
                              image: NetworkImage(_profile?.avatar ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200'),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(_profile?.name ?? _authCtrl.currentUser.value?.name ?? 'Photographer', style: AppTextStyles.titleLarge),
                        if (_profile?.isVerified == true)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified_rounded, color: AppColors.primary, size: 16),
                              const SizedBox(width: 4),
                              Text('Verified', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Quick actions
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Get.to(() => const SubscriptionScreen()),
                          child: _QuickAction(icon: Icons.workspace_premium_rounded, label: 'Subscription', color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── Profile Form ──
                  _SectionTitle('About'),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: TextField(
                      controller: _bioCtrl,
                      maxLines: 4,
                      style: const TextStyle(color: AppColors.white, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Tell clients about your photography style...',
                        hintStyle: TextStyle(color: AppColors.grey, fontSize: 13),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  _SectionTitle('Details'),
                  const SizedBox(height: 12),
                  InputField(controller: _locationCtrl, label: 'Location', icon: Icons.location_on_outlined),
                  const SizedBox(height: 14),
                  InputField(controller: _pricingCtrl, label: 'Price per Hour (₹)', icon: Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
                  const SizedBox(height: 14),
                  InputField(controller: _experienceCtrl, label: 'Experience', icon: Icons.work_outline_rounded),

                  const SizedBox(height: 28),
                  _SectionTitle('Instagram Integration'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF405DE6), Color(0xFF5851DB), Color(0xFF833AB4), Color(0xFFC13584), Color(0xFFE1306C), Color(0xFFFD1D1D)],
                                  begin: Alignment.bottomLeft,
                                  end: Alignment.topRight,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Text('Showcase your Feed', style: AppTextStyles.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Connect your Instagram business account to automatically sync your latest work to your profile.',
                          style: TextStyle(color: AppColors.grey, fontSize: 13, height: 1.4),
                        ),
                        const SizedBox(height: 20),
                        GoldButton(
                          label: 'CONNECT INSTAGRAM',
                          onTap: () async {
                            try {
                              Get.dialog(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
                              // In a real app, this would trigger OAuth
                              await _photographerService.linkInstagram('MOCK_INSTAGRAM_TOKEN');
                              Get.back();
                              Get.snackbar('Success', 'Instagram linked successfully!',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.success.withOpacity(0.1),
                                colorText: AppColors.success);
                            } catch (e) {
                              Get.back();
                              Get.snackbar('Error', 'Failed to link Instagram',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.red.shade50,
                                colorText: Colors.red.shade800);
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),
                  _isSaving
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                      : GoldButton(label: 'SAVE PROFILE', onTap: _saveProfile),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) {
    return Text(title, style: AppTextStyles.labelGold);
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _QuickAction({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: [BoxShadow(color: color.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Text(label, style: AppTextStyles.titleMedium),
          const Spacer(),
          Icon(Icons.chevron_right_rounded, color: AppColors.grey, size: 20),
        ],
      ),
    );
  }
}
