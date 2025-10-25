import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wfh_attendance/repositories/attandance_repository.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  final String token;
  const AttendanceHistoryScreen({Key? key , required this.token}) : super(key: key);

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late AttendanceRepository attendanceRepo;
  List<Map<String, dynamic>> history = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    attendanceRepo = AttendanceRepository(token: widget.token); // ganti runtime nanti
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      final data = await attendanceRepo.getHistory();
      setState(() {
        history = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text('Attendance History'),
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
            ? Center(child: Text(errorMessage!))
            : history.isEmpty
            ? const Center(child: Text('No attendance records yet.'))
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: history.length,
          itemBuilder: (context, index) {
            final item = history[index];
            final dateTime = DateTime.parse(item['time']);
            final formattedTime =
            DateFormat('HH:mm, dd MMM yyyy').format(dateTime);
            final type = item['type'];
            final isCheckIn = type == 'checkin';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isCheckIn
                        ? Colors.green.withOpacity(0.2)
                        : Colors.red.withOpacity(0.2),
                    child: Icon(
                      isCheckIn
                          ? Icons.login
                          : Icons.logout,
                      color: isCheckIn
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCheckIn ? 'Check In' : 'Check Out',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isCheckIn
                                ? Colors.green
                                : Colors.redAccent,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formattedTime,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        if (item['latitude'] != null &&
                            item['longitude'] != null)
                          Text(
                            '📍 ${item['latitude']}, ${item['longitude']}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black45),
                          ),
                        if (item['note'] != null)
                          Text(
                            '📝 ${item['note']}',
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black45),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
