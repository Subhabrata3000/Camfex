import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/gold_button.dart';
import '../home/home_screen.dart'; // PhotographerListItem
import '../photographer/photographer_profile_screen.dart';
import 'search_controller.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final AppSearchController _searchCtrl = Get.put(AppSearchController());
  final _searchFieldCtrl = TextEditingController();

  final _tags = ['Wedding', 'Portrait', 'Fashion', 'Nature', 'Events', 'Food', 'Product', 'Newborn'];

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Filters', style: AppTextStyles.titleLarge),
                TextButton(
                  onPressed: () { 
                    _searchCtrl.maxPrice.value = 20000; 
                    _searchCtrl.minRating.value = 0; 
                    _searchCtrl.selectedTags.clear(); 
                    _searchCtrl.performSearch();
                    Navigator.pop(ctx); 
                  }, 
                  child: const Text('Reset', style: TextStyle(color: AppColors.gold))
                ),
              ]),
              const SizedBox(height: 20),
              Obx(() => Text('Max Price: ₹${_searchCtrl.maxPrice.value.round()}', style: AppTextStyles.titleMedium)),
              Obx(() => Slider(
                value: _searchCtrl.maxPrice.value, min: 2000, max: 20000,
                activeColor: AppColors.gold, inactiveColor: AppColors.divider,
                onChanged: (v) => _searchCtrl.maxPrice.value = v,
              )),
              const SizedBox(height: 16),
              Obx(() => Text('Min Rating: ${_searchCtrl.minRating.value.toStringAsFixed(1)}★', style: AppTextStyles.titleMedium)),
              Obx(() => Slider(
                value: _searchCtrl.minRating.value, min: 0, max: 5,
                activeColor: AppColors.gold, inactiveColor: AppColors.divider,
                onChanged: (v) => _searchCtrl.minRating.value = v,
              )),
              const SizedBox(height: 20),
              const Text('Specialties', style: AppTextStyles.titleMedium),
              const SizedBox(height: 12),
              Obx(() => Wrap(
                spacing: 8, runSpacing: 8,
                children: _tags.map((t) {
                  final sel = _searchCtrl.selectedTags.contains(t);
                  return GestureDetector(
                    onTap: () {
                      if (sel) {
                        _searchCtrl.selectedTags.remove(t);
                      } else {
                        _searchCtrl.selectedTags.add(t);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.gold.withOpacity(0.15) : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: sel ? AppColors.gold : AppColors.divider),
                      ),
                      child: Text(t, style: TextStyle(color: sel ? AppColors.gold : AppColors.greyLight, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  );
                }).toList(),
              )),
              const SizedBox(height: 28),
              GoldButton(label: 'APPLY FILTERS', onTap: () {
                _searchCtrl.performSearch();
                Navigator.pop(ctx);
              }),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Discover', style: AppTextStyles.displayMedium),
                  const SizedBox(height: 4),
                  Text('Find your perfect photographer', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
                        child: TextField(
                          controller: _searchFieldCtrl,
                          style: const TextStyle(color: AppColors.white, fontSize: 15),
                          onChanged: (v) {
                            _searchCtrl.query.value = v;
                            _searchCtrl.performSearch();
                          },
                          decoration: InputDecoration(
                            hintText: 'Search name, style, location…',
                            hintStyle: AppTextStyles.bodyMedium,
                            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey, size: 20),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                            suffixIcon: Obx(() => _searchCtrl.query.value.isNotEmpty ? IconButton(icon: const Icon(Icons.close, color: AppColors.grey, size: 18), onPressed: () { 
                              _searchCtrl.query.value = ''; 
                              _searchFieldCtrl.clear(); 
                              _searchCtrl.performSearch();
                            }) : const SizedBox.shrink()),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _showFilters,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.tune_rounded, color: AppColors.gold, size: 22),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 16),
                  Obx(() => Text('${_searchCtrl.searchResults.length} photographers found', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.gold))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Obx(() {
                if (_searchCtrl.isLoading.value) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.gold));
                }
                if (_searchCtrl.searchResults.isEmpty) {
                  return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.search_off_rounded, color: AppColors.grey, size: 56),
                    const SizedBox(height: 16),
                    Text('No photographers found', style: AppTextStyles.titleMedium.copyWith(color: AppColors.grey)),
                    const SizedBox(height: 8),
                    Text('Try adjusting your filters', style: AppTextStyles.bodyMedium),
                  ]));
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _searchCtrl.searchResults.length,
                  itemBuilder: (_, i) => PhotographerListItem(
                    photographer: _searchCtrl.searchResults[i],
                    heroTagPrefix: 'search-avatar',
                    onTap: () => Get.to(() => PhotographerProfileScreen(photographer: _searchCtrl.searchResults[i], heroTag: 'search-avatar')),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
