import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'volunteer_provider.dart';

class MyTasksScreen extends StatelessWidget {
  const MyTasksScreen({super.key});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF2E7D32);
      case 'accepted':
        return const Color(0xFF1976D2);
      default:
        return Colors.orange;
    }
  }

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

  IconData _requestIcon(String type) {
    final value = type.toLowerCase();

    if (value.contains('medical')) {
      return Icons.medical_services;
    }

    if (value.contains('food')) {
      return Icons.restaurant;
    }

    if (value.contains('water')) {
      return Icons.water_drop;
    }

    if (value.contains('shelter')) {
      return Icons.home;
    }

    return Icons.help_outline;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VolunteerProvider>();
    final tasks = provider.acceptedTasks;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'My Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: tasks.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(30),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 70,
                      color: Color(0xFF90A4AE),
                    ),

                    SizedBox(height: 20),

                    Text(
                      'No Accepted Tasks',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B66),
                      ),
                    ),

                    SizedBox(height: 8),

                    Text(
                      'Accept a nearby request to see it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: tasks.length,

              itemBuilder: (context, index) {
                final task = tasks[index];

                final id = task['id'] ?? 'REQ001';
                final type = task['type'] ?? 'Help Request';
                final location = task['location'] ?? 'Unknown';
                final priority = task['priority'] ?? 'Medium';
                final description = task['description'] ?? '';
                final status = task['status'] ?? 'Accepted';

                final statusColor = _statusColor(status);
                final priorityColor = _priorityColor(priority);

                final isCompleted = status.toLowerCase() == 'completed';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),

                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    elevation: 1,

                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),

                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/task-details',
                          arguments: task,
                        );
                      },

                      child: Padding(
                        padding: const EdgeInsets.all(18),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            // =========================
                            // TITLE
                            // =========================

                            Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,

                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE3F2FD),
                                    shape: BoxShape.circle,
                                  ),

                                  child: Icon(
                                    _requestIcon(type),
                                    color: const Color(0xFF1976D2),
                                  ),
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Text(
                                    type,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF173B66),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            // =========================
                            // REQUEST ID
                            // =========================
                            Text(
                              'Request ID: $id',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 10),

                            // =========================
                            // LOCATION
                            // =========================
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                  color: Color(0xFF1976D2),
                                ),

                                const SizedBox(width: 5),

                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // =========================
                            // DESCRIPTION
                            // =========================
                            if (description.isNotEmpty)
                              Text(
                                description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  height: 1.4,
                                ),
                              ),

                            const SizedBox(height: 14),

                            // =========================
                            // PRIORITY + STATUS
                            // =========================
                            Row(
                              children: [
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
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),

                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),

                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            // =========================
                            // COMPLETE TASK BUTTON
                            // =========================
                            if (!isCompleted)
                              SizedBox(
                                width: double.infinity,
                                height: 46,

                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    provider.completeTask(id);

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Task marked as completed!',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2E7D32),
                                    foregroundColor: Colors.white,

                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),

                                  icon: const Icon(Icons.check_circle_outline),

                                  label: const Text(
                                    'MARK AS COMPLETED',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                            // =========================
                            // COMPLETED MESSAGE
                            // =========================
                            if (isCompleted)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),

                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(12),
                                ),

                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.task_alt,
                                      color: Color(0xFF2E7D32),
                                    ),

                                    SizedBox(width: 8),

                                    Text(
                                      'Task Completed',
                                      style: TextStyle(
                                        color: Color(0xFF2E7D32),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
