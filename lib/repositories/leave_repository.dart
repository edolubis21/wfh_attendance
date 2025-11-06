import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wfh_attendance/config.dart';

class LeaveRepository {
  final String token;

  LeaveRepository({required this.token});

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  Future<List<dynamic>> getLeaves() async {
    final res = await http.get(Uri.parse('$baseUrl/api/leave'), headers: _headers);
    if (res.statusCode != 200) throw Exception('Failed to fetch leaves');
    final data = jsonDecode(res.body);
    return data['leaves'] ?? [];
  }

  Future<void> createLeave({
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final body = jsonEncode({
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'reason': reason,
    });
    final res = await http.post(Uri.parse('$baseUrl/api/leave'), headers: _headers, body: body);
    if (res.statusCode != 201) {
      throw Exception('Failed to submit leave');
    }
  }
}
