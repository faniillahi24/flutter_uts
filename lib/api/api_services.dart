// lib/services/api_service.dart
import 'dart:convert';
import 'package:flutter_uts/models/employee.dart';
import 'package:http/http.dart' as http;


class ApiService {
  static const String _baseUrl = 'http://10.126.66.22:8085';

  // Helper untuk header
  Map<String, String> getHeaders() => {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  // 1. Register Staf
  Future<Map<String, dynamic>> register(
      String username,
      String password,
      String namaStaf,
      ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register.php'),
      headers: getHeaders(),
      body: jsonEncode({
        'username': username,
        'password': password,
        'nama_staf': namaStaf,
      }),
    );
    return jsonDecode(response.body);
  }

  // 2. Login Staf
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login.php'),
      headers: getHeaders(),
      body: jsonEncode({'username': username, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  // 3. List Pegawai
  Future<List<Employee>> getEmployees() async {
    final response = await http.get(Uri.parse('$_baseUrl/list_employees.php'));
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['isSuccess'] == true) {
        List<dynamic> data = decoded['data'];
        return data.map((json) => Employee.fromJson(json)).toList();
      } else {
        throw Exception(decoded['message']);
      }
    } else {
      throw Exception('Gagal terhubung ke server');
    }
  }

  // 4. Tambah Pegawai
  Future<Map<String, dynamic>> addEmployee(Employee employee) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/add_employees.php'),
      headers: getHeaders(),
      body: jsonEncode(employee.toJson()),
    );
    return jsonDecode(response.body);
  }

  // 5. Edit Pegawai
  Future<Map<String, dynamic>> editEmployee(Employee employee) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/edit_employees.php'),
      headers: getHeaders(),
      body: jsonEncode(employee.toJson()),
    );
    return jsonDecode(response.body);
  }

  // 6. Hapus Pegawai
  Future<Map<String, dynamic>> deleteEmployee(int id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/delete_employees.php?id=$id'),
    );
    return jsonDecode(response.body);
  }
}