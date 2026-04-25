import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/network_image_with_fallback.dart';
import '../../core/widgets/shimmer_loading.dart';
import '../../data/models/conversation.dart';
import 'chat_controller.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  String _timeAgo(DateTime? time) {
    if (time == null) return '';
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final ChatController chatCtrl = Get.put(ChatController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Messages', style: AppTextStyles.titleLarge),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.white, size: 22),
            onPressed: () => chatCtrl.fetchConversations(),
          ),
        ],
      ),
      body: Obx(() {
        if (chatCtrl.isLoadingConversations.value) {
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: 5,
            itemBuilder: (_, __) => const ShimmerListItem(),
          );
        }

        if (chatCtrl.conversations.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chat_bubble_outline_rounded,
                    color: AppColors.primary, size: 40),
                ),
                const SizedBox(height: 20),
                const Text('No messages yet', style: AppTextStyles.titleMedium),
                const SizedBox(height: 8),
                Text('Start a conversation by booking\na photographer.',
                  style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
              ],
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => chatCtrl.fetchConversations(),
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: chatCtrl.conversations.length,
            itemBuilder: (_, i) {
              final conv = chatCtrl.conversations[i];
              final other = chatCtrl.otherParticipant(conv);
              final isFirst = i == 0;

              return GestureDetector(
                onTap: () {
                  if (other != null) {
                    Get.to(() => ChatScreen(
                      conversationId: conv.id,
                      participantName: other.name,
                      participantAvatar: other.avatar,
                      receiverId: other.id,
                    ));
                  }
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isFirst
                        ? AppColors.primary.withOpacity(0.05)
                        : AppColors.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isFirst
                          ? AppColors.primary.withOpacity(0.2)
                          : AppColors.divider,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: NetworkImageWithFallback(
                          url: other?.avatar ?? '',
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    other?.name ?? 'User',
                                    style: AppTextStyles.titleMedium
                                        .copyWith(fontSize: 15),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  _timeAgo(conv.updatedAt),
                                  style: AppTextStyles.bodyMedium
                                      .copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              conv.lastMessage ?? 'No messages yet',
                              style: AppTextStyles.bodyMedium
                                  .copyWith(fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
