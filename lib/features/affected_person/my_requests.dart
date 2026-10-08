import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'request_provider.dart';

class MyRequestsScreen extends StatelessWidget {
  const MyRequestsScreen({super.key});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return const Color(0xFF2E7D32);
      case 'completed':
        return const Color(0xFF1976D2);
      case 'rejected':
        return const Color(0xFFC62828);
      default:
        return const Color(0xFFEF6C00);
    }
  }

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'medium':
        return const Color(0xFFEF6C00);
      default:
        return const Color(0xFF2E7D32);
    }
  }

  IconData _requestIcon(String type) {
    final value = type.toLowerCase();

    if (value.contains('medical')) {
      return Icons.medical_services_outlined;
    }

    if (value.contains('food')) {
      return Icons.restaurant_outlined;
    }

    if (value.contains('water')) {
      return Icons.water_drop_outlined;
    }

    if (value.contains('shelter')) {
      return Icons.home_outlined;
    }

    if (value.contains('volunteer')) {
      return Icons.volunteer_activism_outlined;
    }

    if (value.contains('emergency')) {
      return Icons.emergency_outlined;
    }

    return Icons.help_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'My Requests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Consumer<RequestProvider>(
        builder: (context, provider, child) {
          final requests = provider.requests;

          if (requests.isEmpty) {
            return const _EmptyRequests();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: requests.length,

            itemBuilder: (context, index) {
              final request = requests[index];

              final id = request['id'] ?? 'REQ000';
              final type = request['type'] ?? 'Help Request';
              final description = request['description'] ?? '';
              final location = request['location'] ?? 'Unknown';
              final priority = request['priority'] ?? 'Medium';
              final status = request['status'] ?? 'Pending';
              final name = request['name'] ?? 'ReliefConnect User';
              final date = request['date'] ?? 'Today';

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
                        '/request-details',
                        arguments: request,
                      );
                    },

                    child: Padding(
                      padding: const EdgeInsets.all(18),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          // TOP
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
                                  size: 27,
                                ),
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    Text(
                                      type,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF173B66),
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      id,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              _Badge(text: status, color: _statusColor(status)),
                            ],
                          ),

                          const SizedBox(height: 15),

                          // NAME
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline,
                                size: 18,
                                color: Color(0xFF1976D2),
                              ),

                              const SizedBox(width: 6),

                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // DESCRIPTION
                          Text(
                            description,
                            style: const TextStyle(
                              color: Colors.grey,
                              height: 1.4,
                            ),
                          ),

                          const SizedBox(height: 15),

                          // LOCATION
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 19,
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

                              _Badge(
                                text: priority,
                                color: _priorityColor(priority),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // DATE
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                                color: Colors.grey,
                              ),

                              const SizedBox(width: 6),

                              Text(
                                date,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),

                          // VIEW DETAILS
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.end,

                            children: [
                              Text(
                                'View Details',
                                style: TextStyle(
                                  color: Color(0xFF1976D2),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(width: 4),

                              Icon(
                                Icons.chevron_right,
                                color: Color(0xFF1976D2),
                                size: 20,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// =====================================================
// BADGE
// =====================================================

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// =====================================================
// EMPTY REQUESTS
// =====================================================

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(Icons.assignment_outlined, size: 70, color: Colors.grey),

            SizedBox(height: 15),

            Text(
              'No requests yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B66),
              ),
            ),

            SizedBox(height: 8),

            Text(
              'Your emergency requests will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
