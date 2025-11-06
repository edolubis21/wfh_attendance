import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:wfh_attendance/blocs/login/login_bloc.dart';
import 'package:wfh_attendance/pages/attendance_history_screen.dart';
import 'package:wfh_attendance/pages/leave_screen.dart';
import 'package:wfh_attendance/pages/profile_scren.dart';
import 'package:wfh_attendance/repositories/attandance_repository.dart';

class HomeScreen extends StatefulWidget {
  final String token;
  const HomeScreen({Key? key, required this.token}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool? hasCheckedIn;
  String? checkTime;
  bool isLoading = false;
  late AttendanceRepository attendanceRepo;

  @override
  void initState() {
    super.initState();
    attendanceRepo = AttendanceRepository(token: widget.token);
    _fetchStatus();
  }

  Future<void> _fetchStatus() async {
    try {
      final status = await attendanceRepo.getStatus();
      setState(() {
        hasCheckedIn = status['checkedIn'] == true;
        if (status['lastCheckIn'] != null) {
          final parsed = DateTime.parse(status['lastCheckIn']);
          checkTime = DateFormat('HH:mm').format(parsed);
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error fetching status: $e')));
    }
  }

  Future<Position> _getLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services are disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> _handleCheckIn() async {
    if (hasCheckedIn == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already checked in today. Come back tomorrow.')),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      final pos = await _getLocation();
      await attendanceRepo.checkIn(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      setState(() {
        hasCheckedIn = true;
        checkTime = DateFormat('HH:mm').format(DateTime.now());
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Checked in successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to check in: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _handleCheckOut() async {
    if (hasCheckedIn != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You haven’t checked in yet.')),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      final pos = await _getLocation();
      await attendanceRepo.checkOut(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      setState(() {
        hasCheckedIn = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Checked out successfully')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to check out: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final formattedDate = DateFormat('EEEE, d MMMM yyyy').format(now);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: SafeArea(
        child: hasCheckedIn == null
            ? const Center(child: CircularProgressIndicator())
            : Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              _buildHeader(formattedDate),
              const SizedBox(height: 30),
              _buildStatusCard(),
              const Spacer(),
              _buildActionButton(),
              const SizedBox(height: 40),
              _buildBottomMenu(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String date) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Attendance Dashboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF212121),
          ),
        ),
        Text(
          date,
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            hasCheckedIn == true ? Icons.check_circle : Icons.access_time,
            color: hasCheckedIn == true ? Colors.green : Colors.orange,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            hasCheckedIn == true
                ? 'You have checked in today!'
                : 'You haven’t checked in yet.',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (checkTime != null)
            Text(
              'Time: $checkTime',
              style: const TextStyle(color: Colors.black54),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: isLoading
          ? const CircularProgressIndicator()
          : SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          key: ValueKey(hasCheckedIn),
          onPressed: hasCheckedIn == true ? _handleCheckOut : _handleCheckIn,
          style: ElevatedButton.styleFrom(
            backgroundColor: hasCheckedIn == true
                ? Colors.redAccent
                : const Color(0xFF4CAF50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 4,
          ),
          child: Text(
            hasCheckedIn == true ? 'Check Out' : 'Check In',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomMenu() {
    final authState = context.read<LoginBloc>().state;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _menuButton(Icons.history, 'Attendance', () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) =>  AttendanceHistoryScreen(token: widget.token,)),
          );
        }),
        const SizedBox(width: 16),
        _menuButton(Icons.calendar_month, 'Leave', () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => LeaveScreen(token: widget.token)),
          );
        }),
        const SizedBox(width: 16),
        _menuButton(Icons.person, 'Profile', () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) =>  ProfileScreen(
              user: authState.user,
              onLogout: (){},)),
          );
        }),
      ],
    );
  }

  Widget _menuButton(IconData icon, String label, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: const Color(0xFF2196F3)),
        label: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF2196F3),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
