import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../data/models/booking.dart';

class BookingTrackingScreen extends StatelessWidget {
  final Booking booking;
  const BookingTrackingScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final steps = [
      _TrackStep('Booking Placed', 'Your booking request has been submitted.', true, Icons.check_circle_rounded),
      _TrackStep('Photographer Confirmed', 'Arjun confirmed your booking.', true, Icons.check_circle_rounded),
      _TrackStep('Pre-shoot Consultation', 'Schedule a call to discuss details.', false, Icons.phone_outlined),
      _TrackStep('Shoot Day', 'Your session is scheduled.', false, Icons.camera_alt_outlined),
      _TrackStep('Editing & Delivery', 'Photos are being edited.', false, Icons.photo_filter_outlined),
      _TrackStep('Gallery Ready', 'Your photos are ready to view.', false, Icons.photo_library_outlined),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Booking Status', style: AppTextStyles.titleLarge),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Booking card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)]),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6)),
                ],
              ),
              child: Column(children: [
                Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(12), child: NetworkImageWithFallback(url: booking.photographerAvatar, width: 60, height: 60, fit: BoxFit.cover)),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(booking.photographerName, style: AppTextStyles.titleMedium.copyWith(color: Colors.white)),
                    Text(booking.eventType, style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text('Booking ID: #${booking.id.toUpperCase()}', style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: Colors.white60)),
                  ])),
                ]),
                const SizedBox(height: 16),
                Divider(color: Colors.white.withOpacity(0.2)),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(children: [Text('Date', style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: Colors.white60)), const SizedBox(height: 4), Text('${booking.date.day}/${booking.date.month}/${booking.date.year}', style: AppTextStyles.titleMedium.copyWith(fontSize: 14, color: Colors.white))]),
                  Column(children: [Text('Amount', style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: Colors.white60)), const SizedBox(height: 4), Text('₹${booking.amount.round()}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white))]),
                  Column(children: [Text('Status', style: AppTextStyles.bodyMedium.copyWith(fontSize: 11, color: Colors.white60)), const SizedBox(height: 4), Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)), child: const Text('CONFIRMED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)))]),
                ]),
              ]),
            ),
            const SizedBox(height: 28),
            const Align(alignment: Alignment.centerLeft, child: Text('Progress', style: AppTextStyles.titleLarge)),
            const SizedBox(height: 20),
            ...steps.asMap().entries.map((e) {
              final i = e.key;
              final step = e.value;
              final isLast = i == steps.length - 1;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step.done ? AppColors.primary : AppColors.surface,
                        border: Border.all(color: step.done ? AppColors.primary : AppColors.divider, width: 2),
                      ),
                      child: Icon(step.icon, color: step.done ? Colors.white : AppColors.grey, size: 18),
                    ),
                    if (!isLast) Container(width: 2, height: 50, color: step.done ? AppColors.primary.withOpacity(0.4) : AppColors.divider),
                  ]),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 50),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(step.title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: step.done ? AppColors.white : AppColors.grey)),
                        const SizedBox(height: 4),
                        Text(step.subtitle, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
                      ]),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TrackStep {
  final String title, subtitle;
  final bool done;
  final IconData icon;
  const _TrackStep(this.title, this.subtitle, this.done, this.icon);
}
