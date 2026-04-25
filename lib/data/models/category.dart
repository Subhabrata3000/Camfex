class Category {
  final String id;
  final String name;
  final String slug;
  final String? icon;
  final String? description;

  const Category({
    required this.id,
    required this.name,
    this.slug = '',
    this.icon,
    this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      icon: json['icon'],
      description: json['description'],
    );
  }
}
