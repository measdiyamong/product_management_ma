// Model: User
class User {
  final int id;
  final String username;
  final String role;
  final String token;

  // Parameterized constructor with named parameters
  User({
    required this.id,
    required this.username,
    required this.role,
    required this.token,
  });

  // Factory constructor - creates User from JSON map
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['user']['id'],
      username: json['user']['username'],
      role: json['user']['role'],
      token: json['token'],
    );
  }

  bool get isAdmin => role == 'admin';
}
