import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/app_notification.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'booking': return Icons.calendar_today_rounded;
      case 'chat': return Icons.chat_bubble_outline_rounded;
      case 'gallery': return Icons.photo_library_outlined;
      case 'review': return Icons.star_outline_rounded;
      case 'promo': return Icons.local_offer_outlined;
      default: return Icons.notifications_outlined;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'booking': return AppColors.success;
      case 'chat': return AppColors.primary;
      case 'gallery': return const Color(0xFF7C83FD);
      case 'review': return AppColors.primary;
      case 'promo': return AppColors.error;
      default: return AppColors.grey;
    }
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final List<AppNotification> notifications = [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Notifications', style: AppTextStyles.titleLarge),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => Navigator.pop(context)),
        actions: [TextButton(onPressed: () {}, child: const Text('Mark all read', style: TextStyle(color: AppColors.primary, fontSize: 12)))],
      ),
      body: notifications.isEmpty ? const Center(child: Text("No new notifications.", style: AppTextStyles.bodyMedium)) : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: notifications.length,
        itemBuilder: (_, i) {
          final n = notifications[i];
          final color = _colorForType(n.type);
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: n.isRead ? AppColors.cardBg : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: n.isRead ? AppColors.divider : color.withOpacity(0.25)),
              boxShadow: n.isRead ? null : [
                BoxShadow(color: color.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: color.withOpacity(0.10), borderRadius: BorderRadius.circular(12)),
                  child: Icon(_iconForType(n.type), color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: Text(n.title, style: AppTextStyles.titleMedium.copyWith(fontSize: 14))),
                    Text(_timeAgo(n.time), style: AppTextStyles.bodyMedium.copyWith(fontSize: 11)),
                  ]),
                  const SizedBox(height: 4),
                  Text(n.body, style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
                ])),
                if (!n.isRead) ...[
                  const SizedBox(width: 8),
                  Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
