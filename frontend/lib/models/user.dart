class User {
  final String id, name, email, role, token;
  User({required this.id, required this.name, required this.email, required this.role, required this.token});
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['_id'],
    name: json['name'],
    email: json['email'],
    role: json['role'],
    token: json['token'],
  );
}