import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gold_button.dart';
import '../../../core/widgets/input_field.dart';
import '../../../data/models/category.dart';
import '../../../data/services/category_service.dart';

class CustomCategoryScreen extends StatefulWidget {
  const CustomCategoryScreen({super.key});

  @override
  State<CustomCategoryScreen> createState() => _CustomCategoryScreenState();
}

class _CustomCategoryScreenState extends State<CustomCategoryScreen> {
  final CategoryService _categoryService = Get.find<CategoryService>();
  
  var _categories = <Category>[].obs;
  var _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      _isLoading.value = true;
      final data = await _categoryService.getMyCustomCategories();
      _categories.assignAll(data);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load categories');
    } finally {
      _isLoading.value = false;
    }
  }

  void _showAddCategorySheet() {
    final nameCtrl = TextEditingController();
    final slugCtrl = TextEditingController();
    final iconCtrl = TextEditingController();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Create Custom Category', style: AppTextStyles.titleLarge),
            const SizedBox(height: 20),
            InputField(controller: nameCtrl, label: 'Category Name', icon: Icons.category_outlined),
            const SizedBox(height: 12),
            InputField(controller: slugCtrl, label: 'Slug (identifier)', icon: Icons.link_rounded),
            const SizedBox(height: 12),
            InputField(controller: iconCtrl, label: 'Icon Name (e.g. camera)', icon: Icons.insert_emoticon_rounded),
            const SizedBox(height: 32),
            GoldButton(
              label: 'CREATE CATEGORY',
              onTap: () async {
                try {
                  await _categoryService.createCategory({
                    'name': nameCtrl.text.trim(),
                    'slug': slugCtrl.text.trim().toLowerCase().replaceAll(' ', '-'),
                    'icon': iconCtrl.text.trim(),
                  });
                  Get.back();
                  _loadCategories();
                  Get.snackbar('Success', 'Category created successfully');
                } catch (e) {
                  Get.snackbar('Error', 'Failed to create category');
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Categories', style: AppTextStyles.titleLarge),
        actions: [
          IconButton(
            onPressed: _showAddCategorySheet,
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        if (_categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.style_outlined, color: AppColors.grey.withOpacity(0.3), size: 64),
                const SizedBox(height: 16),
                Text('No custom categories', style: AppTextStyles.titleMedium.copyWith(color: AppColors.grey)),
                const SizedBox(height: 8),
                Text('Define your unique photography niche.', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey.withOpacity(0.7))),
                const SizedBox(height: 32),
                GoldButton(label: 'ADD CATEGORY', width: 200, onTap: _showAddCategorySheet),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: _categories.length,
          itemBuilder: (_, i) {
            final cat = _categories[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.category_rounded, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(cat.name, style: AppTextStyles.titleMedium),
                        Text(cat.slug, style: TextStyle(color: AppColors.grey.withOpacity(0.7), fontSize: 12)),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
