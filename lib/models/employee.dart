// lib/models/employee_model.dart
class Employee {
  final int id;
  String name;
  String role;
  String phone;
  String email;
  String department;

  Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    required this.email,
    required this.department,
  });

  // Dari JSON (API) ke Object Dart
  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      role: json['role'],
      phone: json['phone'],
      email: json['email'],
      department: json['department'],
    );
  }

  // Dari Object Dart ke JSON (untuk kirim ke API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'phone': phone,
      'email': email,
      'department': department,
    };
  }
}