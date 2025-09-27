class User {
  final int id;
  final String email;
  final String name;
  final int totalPoints;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.totalPoints,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      totalPoints: json['total_points'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'total_points': totalPoints,
    };
  }
}