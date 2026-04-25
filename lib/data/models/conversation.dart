class Conversation {
  final String id;
  final List<ConversationParticipant> participants;
  final String? lastMessage;
  final DateTime? updatedAt;

  const Conversation({
    required this.id,
    this.participants = const [],
    this.lastMessage,
    this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    List<ConversationParticipant> participants = [];
    if (json['participants'] is List) {
      participants = (json['participants'] as List)
          .map((p) => ConversationParticipant.fromJson(
              p is Map<String, dynamic> ? p : {'_id': p.toString()}))
          .toList();
    }

    return Conversation(
      id: json['_id'] ?? json['id'] ?? '',
      participants: participants,
      lastMessage: json['lastMessage']?.toString() ?? json['lastMsg']?.toString(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  /// Get the other participant (not the current user)
  ConversationParticipant? otherParticipant(String currentUserId) {
    try {
      return participants.firstWhere((p) => p.id != currentUserId);
    } catch (_) {
      return participants.isNotEmpty ? participants.first : null;
    }
  }
}

class ConversationParticipant {
  final String id;
  final String name;
  final String avatar;

  const ConversationParticipant({
    required this.id,
    this.name = '',
    this.avatar = '',
  });

  factory ConversationParticipant.fromJson(Map<String, dynamic> json) {
    String avatar = json['profilePic'] ?? json['avatar'] ?? '';
    if (avatar.isEmpty || avatar == 'no-photo.jpg') {
      avatar = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200';
    }
    return ConversationParticipant(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      avatar: avatar,
    );
  }
}
