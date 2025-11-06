import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wfh_attendance/repositories/leave_repository.dart';

class LeaveScreen extends StatefulWidget {
  final String token;
  const LeaveScreen({super.key, required this.token});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  late LeaveRepository leaveRepo;
  bool isLoading = false;
  List<dynamic> leaves = [];

  final TextEditingController _reasonController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    leaveRepo = LeaveRepository(token: widget.token);
    _fetchLeaves();
  }

  Future<void> _fetchLeaves() async {
    setState(() => isLoading = true);
    try {
      final data = await leaveRepo.getLeaves();
      setState(() => leaves = data);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading leaves: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _submitLeave() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select dates')));
      return;
    }
    setState(() => isLoading = true);
    try {
      await leaveRepo.createLeave(
        startDate: _startDate!,
        endDate: _endDate!,
        reason: _reasonController.text,
      );
      _reasonController.clear();
      _startDate = null;
      _endDate = null;
      await _fetchLeaves();
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Leave request submitted')));
    } catch (e) {
      print("flaksdjflksajdfasdfsdf");
      print(e);
      print("flaksdjflksajdfasdfsdf");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to submit leave: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leave Requests'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _fetchLeaves,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildForm(dateFormat),
            const SizedBox(height: 24),
            const Text(
              'My Leave Requests',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87),
            ),
            const SizedBox(height: 12),
            ...leaves.map((item) => _buildLeaveCard(item, dateFormat)),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(DateFormat fmt) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Apply for Leave',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(isStart: true),
                  child: Text(_startDate == null
                      ? 'Start Date'
                      : fmt.format(_startDate!)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickDate(isStart: false),
                  child: Text(_endDate == null
                      ? 'End Date'
                      : fmt.format(_endDate!)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : _submitLeave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                'Submit',
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildLeaveCard(Map<String, dynamic> item, DateFormat fmt) {
    final start = DateTime.parse(item['start_date']);
    final end = DateTime.parse(item['end_date']);
    final status = item['status'] ?? 'pending';

    Color color;
    switch (status) {
      case 'approved':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.redAccent;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${fmt.format(start)} - ${fmt.format(end)}',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(item['reason'] ?? '-', style: const TextStyle(color: Colors.black54)),
                ]),
          ),
          Chip(
            label: Text(status.toUpperCase(),
                style: const TextStyle(color: Colors.white)),
            backgroundColor: color,
          )
        ],
      ),
    );
  }
}
