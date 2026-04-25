import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/loading_overlay.dart';
import 'auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _authCtrl = Get.find<AuthController>();
  bool _isLogin = true;
  bool _obscure = true;
  String _selectedRole = 'user';
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() => LoadingOverlay.wrap(
        isLoading: _authCtrl.isGlobalLoading.value,
        message: _isLogin ? 'Signing in...' : 'Creating account...',
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header image
              SizedBox(
                height: 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetworkImageWithFallback(
                      url: 'https://images.unsplash.com/photo-1554048612-b6a482bc67e5?w=800',
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [const Color(0x44000000), AppColors.background],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 24, left: 28,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Camfex', style: TextStyle(
                            fontFamily: 'Georgia', fontSize: 28, fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          )),
                          Text(_isLogin ? 'Welcome back' : 'Join today', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Toggle Login / Sign Up
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: _TabButton(label: 'Log In', active: _isLogin, onTap: () => setState(() => _isLogin = true))),
                          Expanded(child: _TabButton(label: 'Sign Up', active: !_isLogin, onTap: () => setState(() => _isLogin = false))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    if (!_isLogin) ...[
                      InputField(controller: _nameCtrl, label: 'Full Name', icon: Icons.person_outline_rounded),
                      const SizedBox(height: 16),
                    ],

                    InputField(controller: _emailCtrl, label: 'Email Address', icon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    InputField(
                      controller: _passCtrl, label: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscure,
                      suffix: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.grey, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),

                    // ── Role Selector (Sign Up only) ──
                    if (!_isLogin) ...[
                      const SizedBox(height: 20),
                      Text('I am a', style: AppTextStyles.titleMedium),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _RoleCard(
                              icon: Icons.person_rounded,
                              label: 'Client',
                              subtitle: 'Book photographers',
                              selected: _selectedRole == 'user',
                              onTap: () => setState(() => _selectedRole = 'user'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RoleCard(
                              icon: Icons.camera_alt_rounded,
                              label: 'Photographer',
                              subtitle: 'Offer services',
                              selected: _selectedRole == 'photographer',
                              onTap: () => setState(() => _selectedRole = 'photographer'),
                            ),
                          ),
                        ],
                      ),
                    ],

                    if (_isLogin) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text('Forgot Password?', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
                      ),
                    ],

                    const SizedBox(height: 32),
                    Obx(() => _authCtrl.isLoading.value 
                      ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
                      : GoldButton(
                          label: _isLogin ? 'LOG IN' : 'CREATE ACCOUNT',
                          onTap: () {
                            if (_isLogin) {
                              _authCtrl.login(_emailCtrl.text.trim(), _passCtrl.text.trim());
                            } else {
                              _authCtrl.register(
                                _nameCtrl.text.trim(),
                                _emailCtrl.text.trim(),
                                _passCtrl.text.trim(),
                                role: _selectedRole,
                              );
                            }
                          },
                        ),
                    ),

                    const SizedBox(height: 28),
                    Row(children: [
                      const Expanded(child: Divider(color: AppColors.divider)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text('or continue with', style: AppTextStyles.bodyMedium),
                      ),
                      const Expanded(child: Divider(color: AppColors.divider)),
                    ]),

                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _SocialButton(label: 'Google', icon: Icons.g_mobiledata_rounded)),
                        const SizedBox(width: 16),
                        Expanded(child: _SocialButton(label: 'Apple', icon: Icons.apple_rounded)),
                      ],
                    ),

                    const SizedBox(height: 28),
                    Center(
                      child: GestureDetector(
                        onTap: () => setState(() => _isLogin = !_isLogin),
                        child: RichText(
                          text: TextSpan(children: [
                            TextSpan(text: _isLogin ? 'Don\'t have an account? ' : 'Already have an account? ', style: AppTextStyles.bodyMedium),
                            TextSpan(text: _isLogin ? 'Sign Up' : 'Log In', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabButton({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label, textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14, fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.grey,
          ),
        ),
      ),
    );
  }
}

/// Role selection card shown only during registration
class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary.withOpacity(0.12) : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: selected ? AppColors.primary : AppColors.grey, size: 24),
            ),
            const SizedBox(height: 10),
            Text(label, style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: selected ? AppColors.primary : AppColors.white,
            )),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(
              fontSize: 11, color: AppColors.grey,
            ), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SocialButton({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.white, size: 22),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
