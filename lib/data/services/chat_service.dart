import 'package:get/get.dart';
import '../../core/network/api_client.dart';
import '../models/conversation.dart';
import '../models/chat_message.dart';

class ChatService extends GetxService {
  final ApiClient _apiClient = Get.find<ApiClient>();

  /// Fetch all conversations for the current user
  Future<List<Conversation>> getConversations() async {
    final response = await _apiClient.dio.get('/chat/conversations');
    final List data = response.data['data'] ?? response.data;
    return data.map((json) => Conversation.fromJson(json)).toList();
  }

  /// Fetch messages for a specific conversation
  Future<List<ChatMessage>> getMessages(String conversationId, {String? currentUserId}) async {
    final response = await _apiClient.dio.get('/chat/$conversationId');
    final List data = response.data['data'] ?? response.data;
    return data
        .map((json) => ChatMessage.fromJson(json, currentUserId: currentUserId))
        .toList();
  }

  /// Send a new message
  Future<ChatMessage> sendMessage(Map<String, dynamic> messageData, {String? currentUserId}) async {
    try {
      final response = await _apiClient.dio.post('/chat', data: messageData);
      final data = response.data['data'] ?? response.data;
      return ChatMessage.fromJson(data, currentUserId: currentUserId);
    } catch (e) {
      print('Error in sendMessage: $e');
      throw Exception('Failed to send message. Please try again later.');
    }
  }
}
