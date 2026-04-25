class Package {
  final String id;
  final String photographerId;
  final String name;
  final String description;
  final double price;
  final String duration;
  final List<String> features;
  final bool isActive;

  Package({
    required this.id,
    required this.photographerId,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    required this.features,
    this.isActive = true,
  });

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      photographerId: json['photographerId']?.toString() ?? json['photographer']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      duration: json['duration']?.toString() ?? '',
      features: (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'duration': duration,
      'features': features,
      'isActive': isActive,
    };
  }
}
