import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wfh_attendance/config.dart';
import '../models/user_model.dart';

class AuthRepository {

  AuthRepository();

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return UserModel.fromJson({
        ...data['user'],
        'token': data['token'], // tambahkan token dari backend
      });
    } else {
      throw Exception(data['message'] ?? 'Registration failed');
    }
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return UserModel.fromJson({
        ...data['user'],
        'token': data['token'], // token dari backend
      });
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }
}
