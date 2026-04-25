import 'package:get/get.dart';
import '../../data/models/photographer.dart';
import '../../data/services/photographer_service.dart';

class AppSearchController extends GetxController {
  final PhotographerService _photographerService = Get.find<PhotographerService>();

  var searchResults = <Photographer>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;

  // Filters
  var query = ''.obs;
  var maxPrice = 20000.0.obs;
  var minRating = 0.0.obs;
  var selectedTags = <String>[].obs;

  // Pagination
  int _currentPage = 1;
  bool _hasMore = true;
  static const int _pageSize = 10;

  // Debounce worker reference — stored so it can't be duplicated
  Worker? _debounceWorker;

  @override
  void onInit() {
    super.onInit();
    // Initialize the debounce worker exactly once.
    // Watches the query observable; fires performSearch 500ms after
    // the user stops typing. This prevents API spam (D, De, Del, Delhi).
    _debounceWorker = debounce(
      query,
      (_) => performSearch(),
      time: const Duration(milliseconds: 500),
    );
    // Initial load with no query
    performSearch();
  }

  @override
  void onClose() {
    // Kill the debounce worker so the garbage collector can free RAM
    _debounceWorker?.dispose();
    super.onClose();
  }

  /// Full search — resets to page 1
  Future<void> performSearch() async {
    try {
      isLoading.value = true;
      _currentPage = 1;
      _hasMore = true;

      final result = await _photographerService.getPhotographers(
        search: query.value.isNotEmpty ? query.value : null,
        category: selectedTags.isNotEmpty ? selectedTags.first : null,
        priceMax: maxPrice.value,
        ratingMin: minRating.value,
        page: _currentPage,
        limit: _pageSize,
      );

      searchResults.assignAll(result.items);
      _hasMore = result.hasMore;
    } catch (e) {
      // Errors are surfaced via the UI's ErrorStateWidget, not snackbars
    } finally {
      isLoading.value = false;
    }
  }

  /// Append next page — called by the ScrollController listener
  Future<void> loadNextPage() async {
    if (!_hasMore || isLoadingMore.value) return;

    try {
      isLoadingMore.value = true;
      _currentPage++;

      final result = await _photographerService.getPhotographers(
        search: query.value.isNotEmpty ? query.value : null,
        category: selectedTags.isNotEmpty ? selectedTags.first : null,
        priceMax: maxPrice.value,
        ratingMin: minRating.value,
        page: _currentPage,
        limit: _pageSize,
      );

      searchResults.addAll(result.items);
      _hasMore = result.hasMore;
    } catch (e) {
      _currentPage--; // roll back so retry fetches the same page
    } finally {
      isLoadingMore.value = false;
    }
  }

  void updateFilters({double? maxPrice, double? minRating, List<String>? tags}) {
    if (maxPrice != null) this.maxPrice.value = maxPrice;
    if (minRating != null) this.minRating.value = minRating;
    if (tags != null) this.selectedTags.assignAll(tags);
    performSearch();
  }
}
