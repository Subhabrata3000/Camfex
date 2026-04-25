class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String avatar;
  final String phone;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatar = '',
    this.phone = '',
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      avatar: json['profilePic'] ?? json['avatar'] ?? '',
      phone: json['phone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'avatar': avatar,
      'phone': phone,
    };
  }
}
