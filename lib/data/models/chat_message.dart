class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime time;
  final bool isMe;

  const ChatMessage({
    required this.id,
    required this.senderId,
    this.receiverId = '',
    required this.text,
    required this.time,
    required this.isMe,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    final senderId = json['sender']?['_id'] ?? json['senderId'] ?? json['sender'] ?? '';
    return ChatMessage(
      id: json['_id'] ?? json['id'] ?? '',
      senderId: senderId,
      receiverId: json['receiver']?['_id'] ?? json['receiverId'] ?? json['receiver'] ?? '',
      text: json['message'] ?? json['text'] ?? json['content'] ?? '',
      time: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : (json['time'] != null
              ? DateTime.tryParse(json['time'].toString()) ?? DateTime.now()
              : DateTime.now()),
      isMe: currentUserId != null ? senderId == currentUserId : false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'receiverId': receiverId,
      'message': text,
    };
  }
}
