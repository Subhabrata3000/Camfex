import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/gold_button.dart';
import '../../data/models/booking.dart';
import 'booking_controller.dart';

class RatingReviewScreen extends StatefulWidget {
  final Booking booking;
  const RatingReviewScreen({super.key, required this.booking});
  @override
  State<RatingReviewScreen> createState() => _RatingReviewScreenState();
}

class _RatingReviewScreenState extends State<RatingReviewScreen> {
  double _rating = 0;
  final _reviewCtrl = TextEditingController();
  List<String> _selectedTags = [];
  bool _isSubmitting = false;
  final _tags = ['Professional', 'Creative', 'Punctual', 'Friendly', 'Skilled Editing', 'Good Communication'];

  Future<void> _submitReview() async {
    if (_rating == 0) {
      Get.snackbar('Required', 'Please select a rating', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final bookingCtrl = Get.find<BookingController>();
      final comment = _reviewCtrl.text.trim().isNotEmpty
          ? _reviewCtrl.text.trim()
          : _selectedTags.join(', ');
      final success = await bookingCtrl.submitReview(widget.booking.id, _rating, comment);
      if (success) {
        Navigator.pop(context);
        Get.snackbar('Thank you!', 'Your review has been submitted 🌟',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppColors.success.withOpacity(0.1),
          colorText: AppColors.success);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Rate Your Experience', style: AppTextStyles.titleLarge),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: NetworkImageWithFallback(url: b.photographerAvatar, width: 80, height: 80, fit: BoxFit.cover)),
            const SizedBox(height: 12),
            Text(b.photographerName, style: AppTextStyles.titleLarge),
            Text(b.eventType, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary)),
            const SizedBox(height: 32),
            const Text('How was your experience?', style: AppTextStyles.titleMedium),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) => GestureDetector(
                onTap: () => setState(() => _rating = i + 1.0),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i < _rating ? AppColors.primary : AppColors.grey,
                    size: 46,
                  ),
                ),
              )),
            ),
            const SizedBox(height: 8),
            Text(
              _rating == 0 ? 'Tap to rate' : _rating >= 5 ? 'Outstanding!' : _rating >= 4 ? 'Great!' : _rating >= 3 ? 'Good' : _rating >= 2 ? 'Fair' : 'Poor',
              style: TextStyle(fontSize: 16, color: _rating > 0 ? AppColors.primary : AppColors.grey, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 28),
            Align(alignment: Alignment.centerLeft, child: Text('What did you like?', style: AppTextStyles.titleMedium)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _tags.map((t) {
                final sel = _selectedTags.contains(t);
                return GestureDetector(
                  onTap: () => setState(() => sel ? _selectedTags.remove(t) : _selectedTags.add(t)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary.withOpacity(0.10) : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? AppColors.primary : AppColors.divider),
                    ),
                    child: Text(t, style: TextStyle(color: sel ? AppColors.primary : AppColors.grey, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Align(alignment: Alignment.centerLeft, child: Text('Write a Review', style: AppTextStyles.titleMedium)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.divider)),
              child: TextField(
                controller: _reviewCtrl,
                maxLines: 5,
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Share your experience with this photographer...',
                  hintStyle: TextStyle(color: AppColors.grey, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 32),
            _isSubmitting
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : GoldButton(label: 'SUBMIT REVIEW', onTap: _submitReview),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
