class Photographer {
  final String id;
  final String userId;
  final String name;
  final String specialty;
  final String location;
  final String bio;
  final String avatar;
  final double rating;
  final double pricePerHour;
  final int reviewCount;
  final int bookingCount;
  final List<String> portfolio;
  final List<String> tags;
  final List<String> categories;
  final String experience;
  final bool isVerified;
  final bool isAvailable;
  final String? subscriptionId;
  final DateTime? trialEndDate;

  const Photographer({
    required this.id,
    this.userId = '',
    required this.name,
    required this.specialty,
    required this.location,
    required this.bio,
    required this.avatar,
    required this.rating,
    required this.pricePerHour,
    required this.reviewCount,
    required this.bookingCount,
    required this.portfolio,
    required this.tags,
    this.categories = const [],
    this.experience = '',
    this.isVerified = false,
    this.isAvailable = true,
    this.subscriptionId,
    this.trialEndDate,
  });

  /// Parses the live API shape where user info is nested:
  /// ```json
  /// {
  ///   "_id": "...",
  ///   "user": { "_id": "...", "name": "...", "profilePic": "..." },
  ///   "bio": "...", "pricing": 150, "location": "...", ...
  /// }
  /// ```
  factory Photographer.fromJson(Map<String, dynamic> json) {
    // Handle nested user object (live API) vs flat structure (legacy)
    final userObj = json['user'];
    String name = '';
    String avatar = '';
    String userId = '';

    if (userObj is Map<String, dynamic>) {
      name = userObj['name'] ?? '';
      avatar = userObj['profilePic'] ?? userObj['avatar'] ?? '';
      userId = userObj['_id'] ?? userObj['id'] ?? '';
    } else {
      name = json['name'] ?? '';
      avatar = json['avatar'] ?? '';
      userId = json['userId'] ?? '';
    }

    // Provide a sensible fallback for avatar
    if (avatar.isEmpty || avatar == 'no-photo.jpg') {
      avatar = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200';
    }

    // Parse categories — can be list of strings or list of objects
    List<String> cats = [];
    if (json['categories'] is List) {
      cats = (json['categories'] as List).map((c) {
        if (c is String) return c;
        if (c is Map) return (c['name'] ?? c['_id'] ?? '').toString();
        return '';
      }).where((s) => s.isNotEmpty).toList();
    }

    // Determine specialty from first category or fallback
    final specialty = cats.isNotEmpty
        ? cats.first
        : (json['category'] ?? json['specialty'] ?? 'Photography');

    return Photographer(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      userId: userId,
      name: name,
      specialty: specialty,
      location: json['location']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
      avatar: avatar,
      rating: _toDouble(json['rating'] ?? json['ratingMin'] ?? 0),
      pricePerHour: _toDouble(json['pricing'] ?? json['pricePerHour'] ?? 0),
      reviewCount: _toInt(json['reviewCount'] ?? 0),
      bookingCount: _toInt(json['bookingCount'] ?? 0),
      portfolio: (json['portfolio'] as List?)?.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList() ?? [],
      tags: (json['tags'] as List?)?.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList() ?? [],
      categories: cats,
      experience: (json['experience'] ?? '').toString(),
      isVerified: json['isVerified'] ?? false,
      isAvailable: json['isAvailable'] ?? true,
      subscriptionId: json['subscription']?.toString(),
      trialEndDate: json['trialEndDate'] != null
          ? DateTime.tryParse(json['trialEndDate'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'location': location,
      'bio': bio,
      'avatar': avatar,
      'rating': rating,
      'pricing': pricePerHour,
      'reviewCount': reviewCount,
      'bookingCount': bookingCount,
      'portfolio': portfolio,
      'tags': tags,
      'categories': categories,
      'experience': experience,
      'isVerified': isVerified,
      'isAvailable': isAvailable,
    };
  }

  static double _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
