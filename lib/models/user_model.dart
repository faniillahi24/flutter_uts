// lib/models/user_model.dart
class User {
  final int id;
  final String username;
  final String namaStaf;

  User({required this.id, required this.username, required this.namaStaf});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      namaStaf: json['nama_staf'],
    );
  }
}