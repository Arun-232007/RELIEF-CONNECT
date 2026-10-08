import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import '../volunteer/volunteer_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final volunteerProvider = context.watch<VolunteerProvider>();

    final user = authProvider.currentUser;

    final name = user?.name ?? 'ReliefConnect User';
    final email = user?.email ?? 'No email available';
    final role = user?.role ?? 'Member';
    final location = user?.location ?? 'Location not available';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Column(
            children: [
              const SizedBox(height: 20),

              // =====================================================
              // PROFILE ICON
              // =====================================================
              Container(
                width: 100,
                height: 100,

                decoration: const BoxDecoration(
                  color: Color(0xFFE3F2FD),
                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.person,
                  size: 55,
                  color: Color(0xFF1976D2),
                ),
              ),

              const SizedBox(height: 18),

              // NAME
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B66),
                ),
              ),

              const SizedBox(height: 6),

              // ROLE
              Text(
                role,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),

              const SizedBox(height: 30),

              // =====================================================
              // ACCOUNT INFORMATION
              // =====================================================
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Account Information',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B66),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              _ProfileItem(
                icon: Icons.person_outline,
                title: 'Name',
                subtitle: name,
              ),

              const SizedBox(height: 12),

              _ProfileItem(
                icon: Icons.email_outlined,
                title: 'Email',
                subtitle: email,
              ),

              const SizedBox(height: 12),

              _ProfileItem(
                icon: Icons.location_on_outlined,
                title: 'Location',
                subtitle: location,
              ),

              const SizedBox(height: 12),

              _ProfileItem(
                icon: Icons.badge_outlined,
                title: 'Role',
                subtitle: role,
              ),

              const SizedBox(height: 25),

              // =====================================================
              // VOLUNTEER STATUS
              // =====================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(17),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFDCE8F5)),
                ),

                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,

                      decoration: BoxDecoration(
                        color: volunteerProvider.isAvailable
                            ? const Color(0xFFE8F5E9)
                            : const Color(0xFFFFEBEE),
                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        volunteerProvider.isAvailable
                            ? Icons.volunteer_activism
                            : Icons.person_off,
                        color: volunteerProvider.isAvailable
                            ? const Color(0xFF2E7D32)
                            : Colors.red,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          const Text(
                            'Volunteer Availability',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF173B66),
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            volunteerProvider.isAvailable
                                ? 'Available to help'
                                : 'Currently unavailable',
                            style: TextStyle(
                              color: volunteerProvider.isAvailable
                                  ? const Color(0xFF2E7D32)
                                  : Colors.red,
                              fontSize: 13,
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

              const SizedBox(height: 12),

              // =====================================================
              // ACTIVE TASKS
              // =====================================================
              _ProfileItem(
                icon: Icons.assignment_outlined,
                title: 'Active Tasks',
                subtitle:
                    '${volunteerProvider.activeTasks} active volunteer task(s)',
              ),

              const SizedBox(height: 12),

              // =====================================================
              // COMPLETED TASKS
              // =====================================================
              _ProfileItem(
                icon: Icons.check_circle_outline,
                title: 'Completed Tasks',
                subtitle:
                    '${volunteerProvider.completedTasks} task(s) completed',
              ),

              const SizedBox(height: 12),

              // =====================================================
              // PEOPLE HELPED
              // =====================================================
              _ProfileItem(
                icon: Icons.people_outline,
                title: 'People Helped',
                subtitle: '${volunteerProvider.peopleHelped} people helped',
              ),

              const SizedBox(height: 28),

              // =====================================================
              // LOGOUT
              // =====================================================
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton.icon(
                  onPressed: () {
                    authProvider.logout();

                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (route) => false,
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  icon: const Icon(Icons.logout),

                  label: const Text(
                    'LOGOUT',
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

// ============================================================
// PROFILE ITEM
// ============================================================

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ProfileItem({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFDCE8F5)),
      ),

      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,

            decoration: const BoxDecoration(
              color: Color(0xFFE3F2FD),
              shape: BoxShape.circle,
            ),

            child: Icon(icon, color: const Color(0xFF1976D2)),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),

                const SizedBox(height: 4),

                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF173B66),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
