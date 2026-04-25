import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gold_button.dart';
import '../../../core/widgets/loading_overlay.dart';
import '../../../data/models/subscription.dart';
import '../../../data/services/subscription_service.dart';
import '../../../features/auth/auth_controller.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});
  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final SubscriptionService _subscriptionService = Get.find<SubscriptionService>();

  var _plans = <SubscriptionPlan>[];
  UserSubscription? _currentSubscription;
  bool _isLoading = true;
  bool _isPurchasing = false;
  String? _selectedPlanId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);
      _plans = await _subscriptionService.getPlans();
      _currentSubscription = await _subscriptionService.getMySubscription();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load subscription data', snackPosition: SnackPosition.BOTTOM);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _purchase(String planId) async {
    try {
      setState(() => _isPurchasing = true);
      await _subscriptionService.purchasePlan(planId);
      Get.snackbar('Success', 'Subscription activated!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.success.withOpacity(0.1),
        colorText: AppColors.success);
      
      // Update global photographer profile state
      await Get.find<AuthController>().loadPhotographerProfile();
      
      _loadData();
    } catch (e) {
      Get.snackbar('Error', 'Purchase failed. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade800);
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Subscription', style: AppTextStyles.titleLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: LoadingOverlay.wrap(
        isLoading: _isPurchasing,
        message: 'Processing purchase...',
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Current status
                    if (_currentSubscription != null)
                      _CurrentPlanCard(subscription: _currentSubscription!)
                    else
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.warning.withOpacity(0.08), AppColors.warning.withOpacity(0.02)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.warning.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.info_outline_rounded, color: AppColors.warning, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('No Active Plan', style: AppTextStyles.titleMedium),
                                  const SizedBox(height: 4),
                                  Text('Subscribe to accept bookings and grow your business.',
                                    style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 28),
                    Text('CHOOSE A PLAN', style: AppTextStyles.labelGold),
                    const SizedBox(height: 16),

                    ..._plans.asMap().entries.map((entry) {
                      final i = entry.key;
                      final plan = entry.value;
                      final isPopular = i == 1; // Professional is the popular pick
                      return _PlanCard(
                        plan: plan,
                        isPopular: isPopular,
                        isSelected: _selectedPlanId == plan.id,
                        onTap: () => setState(() => _selectedPlanId = plan.id),
                        features: _featuresForPlan(plan.id),
                      );
                    }),

                    const SizedBox(height: 28),
                    GoldButton(
                      label: 'SUBSCRIBE NOW',
                      onTap: _selectedPlanId != null ? () => _purchase(_selectedPlanId!) : null,
                    ),
                    const SizedBox(height: 16),
                    Center(child: Text('Cancel anytime. No hidden fees.', style: AppTextStyles.bodyMedium.copyWith(fontSize: 12))),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }

  List<String> _featuresForPlan(String planId) {
    switch (planId) {
      case 'basic':
        return ['Up to 10 bookings/month', 'Basic profile listing', 'Email support'];
      case 'professional':
        return ['Unlimited bookings', 'Featured profile listing', 'Gallery delivery', 'Priority support'];
      case 'premium':
        return ['Everything in Professional', 'Top search placement', 'Analytics dashboard', 'Dedicated account manager'];
      default:
        return ['Standard features'];
    }
  }
}

class _CurrentPlanCard extends StatelessWidget {
  final UserSubscription subscription;
  const _CurrentPlanCard({required this.subscription});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subscription.planName.isNotEmpty ? subscription.planName : 'Active Plan',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: subscription.isActive ? AppColors.success : AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      subscription.isActive ? 'Active' : 'Expired',
                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final bool isPopular;
  final bool isSelected;
  final VoidCallback onTap;
  final List<String> features;

  const _PlanCard({
    required this.plan,
    required this.isPopular,
    required this.isSelected,
    required this.onTap,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.06) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))]
              : null,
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
                    Row(
                      children: [
                        Text(plan.name, style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          color: isSelected ? AppColors.primary : AppColors.white,
                        )),
                        if (isPopular) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('POPULAR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 1)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(plan.duration, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${plan.price.toStringAsFixed(0)}', style: TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800,
                      color: isSelected ? AppColors.primary : AppColors.white,
                    )),
                    Text('/month', style: AppTextStyles.bodyMedium.copyWith(fontSize: 11)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...features.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded,
                    color: isSelected ? AppColors.primary : AppColors.success,
                    size: 16),
                  const SizedBox(width: 8),
                  Text(f, style: AppTextStyles.bodyMedium.copyWith(fontSize: 13)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
