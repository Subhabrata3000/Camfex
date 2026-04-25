/// Represents a subscription plan available for purchase.
class SubscriptionPlan {
  final String id;
  final String name;
  final double price;
  final String duration;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
  });

  /// Matches live API shape:
  /// `{"id":"basic","name":"Basic","price":499,"duration":"30 Days"}`
  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      price: _toDouble(json['price'] ?? 0),
      duration: json['duration'] ?? '',
    );
  }

  static double _toDouble(dynamic v) {
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}

/// Represents the user's current subscription status.
class UserSubscription {
  final String id;
  final String planId;
  final String planName;
  final String status; // 'active', 'expired', 'trial'
  final DateTime? startDate;
  final DateTime? endDate;

  const UserSubscription({
    required this.id,
    this.planId = '',
    this.planName = '',
    this.status = 'inactive',
    this.startDate,
    this.endDate,
  });

  bool get isActive => status == 'active' || status == 'trial';

  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    // Handle nested plan object
    String planId = '';
    String planName = '';
    final plan = json['plan'];
    if (plan is Map<String, dynamic>) {
      planId = plan['id'] ?? plan['_id'] ?? '';
      planName = plan['name'] ?? '';
    } else if (plan is String) {
      planId = plan;
    }

    return UserSubscription(
      id: json['_id'] ?? json['id'] ?? '',
      planId: planId.isNotEmpty ? planId : (json['planId'] ?? ''),
      planName: planName.isNotEmpty ? planName : (json['planName'] ?? ''),
      status: json['status'] ?? 'inactive',
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'].toString())
          : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString())
          : null,
    );
  }
}
