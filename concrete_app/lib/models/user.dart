class User {
  final String id;
  final String username;
  final String token;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.token,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      token: json['token']?.toString() ?? '',
      role: json['role']?.toString() ?? 'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'username': username, 'token': token, 'role': role};
  }
}
