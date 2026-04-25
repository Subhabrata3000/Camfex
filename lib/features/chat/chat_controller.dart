import 'dart:async';
import 'package:get/get.dart';
import '../../data/models/conversation.dart';
import '../../data/models/chat_message.dart';
import '../../data/services/chat_service.dart';
import '../../core/services/storage_service.dart';

class ChatController extends GetxController {
  final ChatService _chatService = Get.find<ChatService>();
  final StorageService _storageService = Get.find<StorageService>();

  var conversations = <Conversation>[].obs;
  var messages = <ChatMessage>[].obs;
  var isLoadingConversations = false.obs;
  var isLoadingMessages = false.obs;
  var isSending = false.obs;

  String? _activeConversationId;
  Timer? _pollTimer;

  String get _currentUserId => _storageService.getUserId() ?? '';

  @override
  void onInit() {
    super.onInit();
    fetchConversations();
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    super.onClose();
  }

  Future<void> fetchConversations() async {
    try {
      isLoadingConversations.value = true;
      conversations.value = await _chatService.getConversations();
    } catch (e) {
      print('Failed to load conversations: $e');
    } finally {
      isLoadingConversations.value = false;
    }
  }

  Future<void> loadMessages(String conversationId) async {
    try {
      _activeConversationId = conversationId;
      isLoadingMessages.value = true;
      messages.value = await _chatService.getMessages(
        conversationId,
        currentUserId: _currentUserId,
      );
      _startPolling(conversationId);
    } catch (e) {
      print('Failed to load messages: $e');
    } finally {
      isLoadingMessages.value = false;
    }
  }

  Future<void> sendMessage(String receiverId, String text) async {
    if (text.trim().isEmpty) return;
    try {
      isSending.value = true;
      final msg = await _chatService.sendMessage({
        'receiverId': receiverId,
        'message': text.trim(),
      }, currentUserId: _currentUserId);
      messages.add(msg);
    } catch (e) {
      Get.snackbar('Error', 'Failed to send message',
        snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSending.value = false;
    }
  }

  void _startPolling(String conversationId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (_activeConversationId == conversationId) {
        try {
          final updated = await _chatService.getMessages(
            conversationId,
            currentUserId: _currentUserId,
          );
          if (updated.length != messages.length) {
            messages.value = updated;
          }
        } catch (_) {}
      }
    });
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _activeConversationId = null;
  }

  /// Get the other participant for display
  ConversationParticipant? otherParticipant(Conversation conv) {
    return conv.otherParticipant(_currentUserId);
  }
}
