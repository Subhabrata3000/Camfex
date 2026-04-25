import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/photographer.dart';
import '../../data/services/photographer_service.dart';

class HomeController extends GetxController {
  final PhotographerService _photographerService = Get.find<PhotographerService>();

  var topPhotographers = <Photographer>[].obs;
  var nearYouPhotographers = <Photographer>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var hasError = false.obs;

  // Pagination state for "Near You" infinite scroll
  int _nearYouPage = 1;
  bool _nearYouHasMore = true;
  static const int _pageSize = 10;

  // Current category filter
  String? _activeCategory;

  /// ScrollController for infinite scroll — MUST be disposed when the
  /// controller dies, or the listener leaks memory across navigations.
  late ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);
    fetchHomeData();
  }

  @override
  void onClose() {
    // Kill the scroll listener so the GC can reclaim the RAM
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.onClose();
  }

  /// Fires when the user scrolls near the bottom of the list
  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 200) {
      loadMoreNearYou();
    }
  }

  Future<void> fetchHomeData() async {
    try {
      hasError.value = false;
      isLoading.value = true;
      _nearYouPage = 1;
      _nearYouHasMore = true;

      // Fetch top photographers (first page, no category filter)
      final topResult = await _photographerService.getPhotographers(
        ratingMin: 0.0,
        page: 1,
        limit: _pageSize,
      );
      topPhotographers.assignAll(topResult.items);

      // Fetch near you (first page, with optional category)
      final nearResult = await _photographerService.getPhotographers(
        category: _activeCategory,
        page: 1,
        limit: _pageSize,
      );
      nearYouPhotographers.assignAll(nearResult.items);
      _nearYouHasMore = nearResult.hasMore;
    } catch (e) {
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Append next page of "Near You" photographers.
  /// Called by the ScrollController listener when near bottom.
  Future<void> loadMoreNearYou() async {
    if (!_nearYouHasMore || isLoadingMore.value) return;

    try {
      isLoadingMore.value = true;
      _nearYouPage++;

      final result = await _photographerService.getPhotographers(
        category: _activeCategory,
        page: _nearYouPage,
        limit: _pageSize,
      );

      nearYouPhotographers.addAll(result.items);
      _nearYouHasMore = result.hasMore;
    } catch (e) {
      _nearYouPage--; // Roll back so retry hits the same page
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Filter by category — resets Near You pagination
  Future<void> filterByCategory(String category) async {
    _activeCategory = category == 'All' ? null : category;
    try {
      isLoading.value = true;
      _nearYouPage = 1;
      _nearYouHasMore = true;

      final result = await _photographerService.getPhotographers(
        category: _activeCategory,
        page: 1,
        limit: _pageSize,
      );
      nearYouPhotographers.assignAll(result.items);
      _nearYouHasMore = result.hasMore;
    } catch (e) {
      print('Filter error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
