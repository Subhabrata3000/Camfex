import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/gold_button.dart';
import '../../../core/widgets/input_field.dart';
import '../../../data/models/package.dart';
import '../../../data/services/package_service.dart';

class PackageManagementScreen extends StatefulWidget {
  const PackageManagementScreen({super.key});

  @override
  State<PackageManagementScreen> createState() => _PackageManagementScreenState();
}

class _PackageManagementScreenState extends State<PackageManagementScreen> {
  final PackageService _packageService = Get.find<PackageService>();
  
  var _packages = <Package>[].obs;
  var _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    try {
      _isLoading.value = true;
      final data = await _packageService.getMyPackages();
      _packages.assignAll(data);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load packages');
    } finally {
      _isLoading.value = false;
    }
  }

  void _showAddPackageSheet({Package? existingPackage}) {
    final nameCtrl = TextEditingController(text: existingPackage?.name);
    final descCtrl = TextEditingController(text: existingPackage?.description);
    final priceCtrl = TextEditingController(text: existingPackage?.price.toString());
    final durationCtrl = TextEditingController(text: existingPackage?.duration);
    final featuresCtrl = TextEditingController(text: existingPackage?.features.join(', '));

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(existingPackage == null ? 'Create New Package' : 'Edit Package', style: AppTextStyles.titleLarge),
              const SizedBox(height: 20),
              InputField(controller: nameCtrl, label: 'Package Name', icon: Icons.label_outline_rounded),
              const SizedBox(height: 12),
              InputField(controller: descCtrl, label: 'Description', icon: Icons.description_outlined, maxLines: 2),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: InputField(controller: priceCtrl, label: 'Price (₹)', icon: Icons.currency_rupee_rounded, keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: InputField(controller: durationCtrl, label: 'Duration', icon: Icons.timer_outlined)),
                ],
              ),
              const SizedBox(height: 12),
              InputField(controller: featuresCtrl, label: 'Features (comma separated)', icon: Icons.list_rounded),
              const SizedBox(height: 32),
              GoldButton(
                label: existingPackage == null ? 'CREATE PACKAGE' : 'UPDATE PACKAGE',
                onTap: () async {
                  final data = {
                    'name': nameCtrl.text.trim(),
                    'description': descCtrl.text.trim(),
                    'price': double.tryParse(priceCtrl.text.trim()) ?? 0,
                    'duration': durationCtrl.text.trim(),
                    'features': featuresCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                  };
                  
                  try {
                    if (existingPackage == null) {
                      await _packageService.createPackage(data);
                    } else {
                      await _packageService.updatePackage(existingPackage.id, data);
                    }
                    Get.back();
                    _loadPackages();
                    Get.snackbar('Success', 'Package saved successfully');
                  } catch (e) {
                    Get.snackbar('Error', 'Failed to save package');
                  }
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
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
        title: const Text('Manage Packages', style: AppTextStyles.titleLarge),
        actions: [
          IconButton(
            onPressed: () => _showAddPackageSheet(),
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        if (_packages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, color: AppColors.grey.withOpacity(0.3), size: 64),
                const SizedBox(height: 16),
                Text('No packages yet', style: AppTextStyles.titleMedium.copyWith(color: AppColors.grey)),
                const SizedBox(height: 8),
                Text('Create your first service package to start receiving bookings.', 
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey.withOpacity(0.7))),
                const SizedBox(height: 32),
                GoldButton(label: 'CREATE PACKAGE', width: 200, onTap: () => _showAddPackageSheet()),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: _packages.length,
          itemBuilder: (_, i) {
            final pkg = _packages[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(pkg.name, style: AppTextStyles.titleMedium.copyWith(fontSize: 18)),
                      ),
                      Text('₹${pkg.price.toInt()}', style: AppTextStyles.titleLarge.copyWith(color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(pkg.duration, style: TextStyle(color: AppColors.primary.withOpacity(0.7), fontWeight: FontWeight.w600, fontSize: 12)),
                  const SizedBox(height: 12),
                  Text(pkg.description, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey, height: 1.4)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: pkg.features.map((f) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_rounded, color: AppColors.primary, size: 12),
                          const SizedBox(width: 4),
                          Text(f, style: const TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showAddPackageSheet(existingPackage: pkg),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            side: const BorderSide(color: AppColors.divider),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final confirm = await Get.dialog<bool>(
                              AlertDialog(
                                title: const Text('Delete Package?'),
                                content: const Text('This action cannot be undone.'),
                                actions: [
                                  TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Get.back(result: true), child: const Text('Delete', style: TextStyle(color: AppColors.error))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await _packageService.deletePackage(pkg.id);
                              _loadPackages();
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                          label: const Text('Delete'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: const BorderSide(color: AppColors.divider),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
