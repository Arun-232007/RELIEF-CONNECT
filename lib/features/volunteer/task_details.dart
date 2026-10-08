import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../affected_person/request_provider.dart';
import 'volunteer_provider.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen({super.key});

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    final Map<String, String> request = args is Map
        ? Map<String, String>.from(
            args.map(
              (key, value) => MapEntry(key.toString(), value.toString()),
            ),
          )
        : <String, String>{};

    final id = request['id'] ?? 'REQ001';
    final type = request['type'] ?? 'Emergency Assistance';
    final description = request['description'] ?? 'Assistance requested.';
    final location = request['location'] ?? 'Unknown';
    final priority = request['priority'] ?? 'Medium';
    final status = request['status'] ?? 'Pending';

    final priorityColor = _priorityColor(priority);

    final isAccepted = status.toLowerCase() == 'accepted';
    final isCompleted = status.toLowerCase() == 'completed';
    final isRejected = status.toLowerCase() == 'rejected';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'Task Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              // =========================
              // REQUEST SUMMARY CARD
              // =========================

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFDCE8F5)),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        Container(
                          width: 55,
                          height: 55,

                          decoration: const BoxDecoration(
                            color: Color(0xFFE3F2FD),
                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.assignment,
                            color: Color(0xFF1976D2),
                            size: 28,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Text(
                            type,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF173B66),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    _InfoRow(
                      icon: Icons.confirmation_number_outlined,
                      title: 'Request ID',
                      value: id,
                    ),

                    const SizedBox(height: 15),

                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      title: 'Location',
                      value: location,
                    ),

                    const SizedBox(height: 15),

                    // PRIORITY
                    Row(
                      children: [
                        const Icon(
                          Icons.priority_high,
                          color: Color(0xFF1976D2),
                          size: 21,
                        ),

                        const SizedBox(width: 10),

                        const Text(
                          'Priority: ',
                          style: TextStyle(
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),

                          decoration: BoxDecoration(
                            color: priorityColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),

                          child: Text(
                            priority,
                            style: TextStyle(
                              color: priorityColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    _InfoRow(
                      icon: Icons.info_outline,
                      title: 'Status',
                      value: status,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // =========================
              // HELP REQUIRED
              // =========================
              const Text(
                'Help Required',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B66),
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFDCE8F5)),
                ),

                child: Text(
                  description,
                  style: const TextStyle(
                    color: Colors.grey,
                    height: 1.5,
                    fontSize: 15,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // =========================
              // ACCEPT REQUEST
              // =========================
              if (!isAccepted && !isCompleted && !isRejected)
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton.icon(
                    onPressed: () {
                      final volunteerProvider = context
                          .read<VolunteerProvider>();

                      final requestProvider = context.read<RequestProvider>();

                      // Add task to volunteer's accepted tasks.
                      volunteerProvider.acceptTask(request);

                      // Update request status.
                      requestProvider.updateStatus(id, 'Accepted');

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Request accepted successfully!'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );

                      Navigator.pop(context);
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    icon: const Icon(Icons.volunteer_activism),

                    label: const Text(
                      'ACCEPT REQUEST',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              // =========================
              // ALREADY ACCEPTED MESSAGE
              // =========================
              if (isAccepted)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFA5D6A7)),
                  ),

                  child: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Color(0xFF2E7D32)),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'This request has already been accepted.',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // =========================
              // COMPLETED MESSAGE
              // =========================
              if (isCompleted)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF90CAF9)),
                  ),

                  child: const Row(
                    children: [
                      Icon(Icons.task_alt, color: Color(0xFF1976D2)),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'This request has been completed.',
                          style: TextStyle(
                            color: Color(0xFF1976D2),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              // =========================
              // GO BACK
              // =========================
              SizedBox(
                width: double.infinity,
                height: 52,

                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(Icons.arrow_back),

                  label: const Text(
                    'GO BACK',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// INFO ROW
// =====================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1976D2), size: 21),

        const SizedBox(width: 10),

        Text(
          '$title: ',
          style: const TextStyle(
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),

        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
