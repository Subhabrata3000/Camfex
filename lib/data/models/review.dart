class Review {
  final String id;
  final String userName;
  final String comment;
  final String userAvatar;
  final double rating;
  final DateTime date;
  final String bookingId;

  const Review({
    required this.id,
    required this.userName,
    required this.comment,
    required this.userAvatar,
    required this.rating,
    required this.date,
    this.bookingId = '',
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    // Handle populated user reference
    String userName = 'Anonymous';
    String userAvatar = '';
    final user = json['user'] ?? json['reviewer'];
    if (user is Map<String, dynamic>) {
      userName = user['name'] ?? 'Anonymous';
      userAvatar = user['profilePic'] ?? user['avatar'] ?? '';
    } else {
      userName = json['userName'] ?? json['reviewerName'] ?? 'Anonymous';
      userAvatar = json['userAvatar'] ?? json['reviewerAvatar'] ?? '';
    }

    return Review(
      id: json['_id'] ?? json['id'] ?? '',
      userName: userName,
      userAvatar: userAvatar,
      comment: json['comment'] ?? json['text'] ?? '',
      rating: _toDouble(json['rating'] ?? 0),
      date: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      bookingId: json['booking']?.toString() ?? json['bookingId']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'comment': comment,
      'rating': rating,
    };
  }

  static double _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
