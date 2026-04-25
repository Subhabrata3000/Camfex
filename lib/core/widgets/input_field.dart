import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final int maxLines;
  const InputField({super.key, required this.controller, required this.label, required this.icon, this.obscure = false, this.keyboardType, this.suffix, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.white, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTextStyles.bodyMedium,
          prefixIcon: Icon(icon, color: AppColors.grey, size: 20),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          floatingLabelStyle: const TextStyle(color: AppColors.primary, fontSize: 12),
        ),
      ),
    );
  }
}
