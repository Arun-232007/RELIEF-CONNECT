import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../affected_person/request_provider.dart';
import 'volunteer_provider.dart';

class NearbyRequestsScreen extends StatelessWidget {
  const NearbyRequestsScreen({super.key});

  Color _priorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFE53935);
      case 'medium':
        return const Color(0xFFEF6C00);
      case 'low':
        return const Color(0xFF2E7D32);
      default:
        return Colors.grey;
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
          'Nearby Requests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          Consumer<VolunteerProvider>(
            builder: (context, volunteerProvider, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: volunteerProvider.isAvailable
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      volunteerProvider.isAvailable ? 'Available' : 'Offline',
                      style: TextStyle(
                        color: volunteerProvider.isAvailable
                            ? const Color(0xFF2E7D32)
                            : const Color(0xFFC62828),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: Consumer2<RequestProvider, VolunteerProvider>(
        builder: (context, requestProvider, volunteerProvider, child) {
          final requests = requestProvider.requests.where((request) {
            final status = request['status'] ?? 'Pending';

            return status != 'Completed' &&
                status != 'Rejected' &&
                status != 'Accepted';
          }).toList();

          if (requests.isEmpty) {
            return const _EmptyNearbyRequests();
          }

          return RefreshIndicator(
            onRefresh: () async {
              await Future.delayed(const Duration(milliseconds: 500));
            },

            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),

              padding: const EdgeInsets.all(20),

              itemCount: requests.length,

              itemBuilder: (context, index) {
                final request = requests[index];

                final id = request['id'] ?? 'REQ000';
                final name = request['name'] ?? 'ReliefConnect User';
                final type = request['type'] ?? 'Help Request';
                final description = request['description'] ?? '';
                final location = request['location'] ?? 'Unknown';
                final priority = request['priority'] ?? 'Medium';
                final status = request['status'] ?? 'Pending';
                final date = request['date'] ?? 'Today';

                final priorityColor = _priorityColor(priority);

                final alreadyAccepted = volunteerProvider.isTaskAccepted(id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),

                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    elevation: 1,

                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),

                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/task-details',
                          arguments: request,
                        );
                      },

                      child: Padding(
                        padding: const EdgeInsets.all(18),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            // =================================================
                            // TOP ROW
                            // =================================================

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Container(
                                  width: 54,
                                  height: 54,

                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE3F2FD),
                                    shape: BoxShape.circle,
                                  ),

                                  child: Icon(
                                    _requestIcon(type),
                                    color: const Color(0xFF1976D2),
                                    size: 28,
                                  ),
                                ),

                                const SizedBox(width: 14),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      Text(
                                        type,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF173B66),
                                        ),
                                      ),

                                      const SizedBox(height: 5),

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

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),

                                  decoration: BoxDecoration(
                                    color: priorityColor.withValues(
                                      alpha: 0.10,
                                    ),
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
                              ],
                            ),

                            const SizedBox(height: 16),

                            // =================================================
                            // PERSON
                            // =================================================
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline,
                                  size: 18,
                                  color: Color(0xFF1976D2),
                                ),

                                const SizedBox(width: 7),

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

                            // =================================================
                            // DESCRIPTION
                            // =================================================
                            Text(
                              description.isEmpty
                                  ? 'No description provided.'
                                  : description,
                              style: const TextStyle(
                                color: Colors.grey,
                                height: 1.4,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 15),

                            // =================================================
                            // LOCATION + DATE
                            // =================================================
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
                              ],
                            ),

                            const SizedBox(height: 9),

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

                                const Spacer(),

                                Text(
                                  status,
                                  style: const TextStyle(
                                    color: Color(0xFFEF6C00),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 17),

                            // =================================================
                            // VIEW & ACCEPT BUTTON
                            // =================================================
                            SizedBox(
                              width: double.infinity,
                              height: 48,

                              child: ElevatedButton.icon(
                                onPressed: !volunteerProvider.isAvailable
                                    ? () {
                                        _showOfflineMessage(context);
                                      }
                                    : alreadyAccepted
                                    ? null
                                    : () {
                                        Navigator.pushNamed(
                                          context,
                                          '/task-details',
                                          arguments: request,
                                        );
                                      },

                                icon: Icon(
                                  !volunteerProvider.isAvailable
                                      ? Icons.visibility_off_outlined
                                      : alreadyAccepted
                                      ? Icons.check
                                      : Icons.volunteer_activism,
                                ),

                                label: Text(
                                  !volunteerProvider.isAvailable
                                      ? 'GO ONLINE TO ACCEPT'
                                      : alreadyAccepted
                                      ? 'TASK ACCEPTED'
                                      : 'VIEW & ACCEPT',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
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
        },
      ),
    );
  }

  void _showOfflineMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'You are offline. Turn on your volunteer availability first.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _EmptyNearbyRequests extends StatelessWidget {
  const _EmptyNearbyRequests();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              width: 90,
              height: 90,

              decoration: const BoxDecoration(
                color: Color(0xFFE3F2FD),
                shape: BoxShape.circle,
              ),

              child: const Icon(
                Icons.inbox_outlined,
                size: 45,
                color: Color(0xFF1976D2),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'No active requests nearby',
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B66),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'New emergency requests will appear here when people need assistance.',
              textAlign: TextAlign.center,

              style: TextStyle(color: Colors.grey, height: 1.5),
            ),

            const SizedBox(height: 22),

            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },

              icon: const Icon(Icons.arrow_back),

              label: const Text(
                'BACK TO DASHBOARD',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
