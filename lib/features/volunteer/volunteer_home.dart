import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'volunteer_provider.dart';

class VolunteerHome extends StatelessWidget {
  const VolunteerHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'Volunteer Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),

      body: SafeArea(
        child: Consumer<VolunteerProvider>(
          builder: (context, volunteerProvider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hello Volunteer 👋',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    'Help someone today.',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B66),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // =====================================================
                  // AVAILABILITY CARD
                  // =====================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: volunteerProvider.isAvailable
                          ? const Color(0xFFE8F5E9)
                          : const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: volunteerProvider.isAvailable
                            ? const Color(0xFFC8E6C9)
                            : const Color(0xFFFFCDD2),
                      ),
                    ),

                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: volunteerProvider.isAvailable
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFC62828),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            volunteerProvider.isAvailable
                                ? Icons.volunteer_activism
                                : Icons.visibility_off_outlined,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                volunteerProvider.isAvailable
                                    ? 'You are Available'
                                    : 'You are Offline',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: volunteerProvider.isAvailable
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFFC62828),
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                volunteerProvider.isAvailable
                                    ? 'Nearby people can receive your help.'
                                    : 'You will not receive new task requests.',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Switch(
                          value: volunteerProvider.isAvailable,
                          onChanged: (_) {
                            volunteerProvider.toggleAvailability();
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // =====================================================
                  // STATISTICS
                  // =====================================================
                  const Text(
                    'Your Activity',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B66),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.pending_actions_outlined,
                          title: 'Active',
                          value: volunteerProvider.activeTasks.toString(),
                          background: const Color(0xFFFFF3E0),
                          iconColor: const Color(0xFFEF6C00),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _StatCard(
                          icon: Icons.check_circle_outline,
                          title: 'Completed',
                          value: volunteerProvider.completedTasks.toString(),
                          background: const Color(0xFFE8F5E9),
                          iconColor: const Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people_outline,
                          title: 'People Helped',
                          value: volunteerProvider.peopleHelped.toString(),
                          background: const Color(0xFFE3F2FD),
                          iconColor: const Color(0xFF1976D2),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _StatCard(
                          icon: Icons.task_alt_outlined,
                          title: 'My Tasks',
                          value: volunteerProvider.acceptedTasks.length
                              .toString(),
                          background: const Color(0xFFF3E5F5),
                          iconColor: const Color(0xFF7B1FA2),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // =====================================================
                  // VOLUNTEER SERVICES
                  // =====================================================
                  const Text(
                    'Volunteer Services',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B66),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _DashboardCard(
                    icon: Icons.location_on_outlined,
                    title: 'Nearby Requests',
                    subtitle: 'Find people who need help near you.',
                    onTap: () {
                      Navigator.pushNamed(context, '/nearby-requests');
                    },
                  ),

                  const SizedBox(height: 14),

                  _DashboardCard(
                    icon: Icons.assignment_turned_in_outlined,
                    title: 'My Tasks',
                    subtitle: 'View accepted and completed tasks.',
                    onTap: () {
                      Navigator.pushNamed(context, '/my-tasks');
                    },
                  ),

                  const SizedBox(height: 14),

                  _DashboardCard(
                    icon: Icons.person_outline,
                    title: 'My Profile',
                    subtitle: 'View and manage your volunteer profile.',
                    onTap: () {
                      Navigator.pushNamed(context, '/profile');
                    },
                  ),

                  const SizedBox(height: 25),

                  // =====================================================
                  // MOTIVATION CARD
                  // =====================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: const Color(0xFF1976D2),
                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.favorite_outline,
                          color: Colors.white,
                          size: 28,
                        ),

                        SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Every action matters ❤️',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 6),

                              Text(
                                'Your time and effort can help someone get through an emergency safely.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // =====================================================
                  // INFORMATION
                  // =====================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFDCE8F5)),
                    ),

                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF1976D2)),

                        SizedBox(width: 12),

                        Expanded(
                          child: Text(
                            'Check nearby requests regularly and accept tasks that you can safely handle.',
                            style: TextStyle(color: Colors.grey, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ============================================================
// STAT CARD
// ============================================================

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color background;
  final Color iconColor;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.background,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCE8F5)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: background,
              shape: BoxShape.circle,
            ),

            child: Icon(icon, color: iconColor, size: 23),
          ),

          const SizedBox(height: 12),

          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFF173B66),
            ),
          ),

          const SizedBox(height: 3),

          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ============================================================
// DASHBOARD CARD
// ============================================================

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),

        child: Container(
          padding: const EdgeInsets.all(18),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE8F5)),
          ),

          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,

                decoration: const BoxDecoration(
                  color: Color(0xFFE3F2FD),
                  shape: BoxShape.circle,
                ),

                child: Icon(icon, color: Color(0xFF1976D2), size: 28),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B66),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey, height: 1.4),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.chevron_right, color: Color(0xFF1976D2)),
            ],
          ),
        ),
      ),
    );
  }
}
