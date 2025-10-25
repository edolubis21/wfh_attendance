import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wfh_attendance/config.dart';

class AttendanceRepository {
  final String token;

  AttendanceRepository({required this.token});

  Future<void> checkIn({
    required double latitude,
    required double longitude,
    String? note,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/attendance/checkin'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'latitude': latitude,
        'longitude': longitude,
        'note': note ?? '',
      }),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Check-in failed');
    }
  }

  Future<void> checkOut({
    required double latitude,
    required double longitude,
    String? note,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/attendance/checkout'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'latitude': latitude,
        'longitude': longitude,
        'note': note ?? '',
      }),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Check-out failed');
    }
  }

  Future<Map<String, dynamic>> getStatus() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/attendance/status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to fetch status');
    }
  }

  Future<bool> hasCheckedInToday() async {
    final status = await getStatus();
    return status['checkedIn'] == true;
  }


  Future<List<Map<String, dynamic>>> getHistory() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/attendance/history'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['history']);
    } else {
      throw Exception('Failed to fetch attendance history');
    }
  }


}
