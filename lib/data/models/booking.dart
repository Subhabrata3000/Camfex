class Booking {
  final String id;
  final String photographerId;
  final String photographerName;
  final String photographerAvatar;
  final String clientId;
  final String clientName;
  final String eventType;
  final String location;
  final String status;
  final DateTime date;
  final double amount;
  final String? notes;

  const Booking({
    required this.id,
    required this.photographerId,
    required this.photographerName,
    required this.photographerAvatar,
    this.clientId = '',
    this.clientName = '',
    required this.eventType,
    required this.location,
    required this.status,
    required this.date,
    required this.amount,
    this.notes,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    // Handle populated photographer reference
    String photographerId = '';
    String photographerName = 'Unknown Photographer';
    String photographerAvatar = '';

    final photographer = json['photographer'] ?? json['photographerId'];
    if (photographer is Map<String, dynamic>) {
      // Photographer might be populated with nested user
      photographerId = photographer['_id'] ?? photographer['id'] ?? '';
      final user = photographer['user'];
      if (user is Map<String, dynamic>) {
        photographerName = user['name'] ?? 'Unknown Photographer';
        photographerAvatar = user['profilePic'] ?? user['avatar'] ?? '';
      } else {
        photographerName = photographer['name'] ?? 'Unknown Photographer';
        photographerAvatar = photographer['avatar'] ?? '';
      }
    } else if (photographer is String) {
      photographerId = photographer;
      photographerName = json['photographerName'] ?? 'Unknown Photographer';
      photographerAvatar = json['photographerAvatar'] ?? '';
    }

    // Handle populated client reference
    String clientId = '';
    String clientName = '';
    final client = json['client'] ?? json['user'] ?? json['clientId'];
    if (client is Map<String, dynamic>) {
      clientId = client['_id'] ?? client['id'] ?? '';
      clientName = client['name'] ?? '';
    } else if (client is String) {
      clientId = client;
      clientName = json['clientName'] ?? '';
    }

    // Fix avatar fallback
    if (photographerAvatar.isEmpty || photographerAvatar == 'no-photo.jpg') {
      photographerAvatar = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200';
    }

    return Booking(
      id: json['_id'] ?? json['id'] ?? '',
      photographerId: photographerId,
      photographerName: photographerName,
      photographerAvatar: photographerAvatar,
      clientId: clientId,
      clientName: clientName,
      eventType: json['eventType'] ?? json['service'] ?? 'Event',
      location: json['location'] ?? '',
      status: json['status'] ?? 'pending',
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      amount: _toDouble(json['amount'] ?? json['totalAmount'] ?? 0),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'photographerId': photographerId,
      'photographerName': photographerName,
      'photographerAvatar': photographerAvatar,
      'clientId': clientId,
      'clientName': clientName,
      'eventType': eventType,
      'location': location,
      'status': status,
      'date': date.toIso8601String(),
      'amount': amount,
      'notes': notes,
    };
  }

  static double _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
