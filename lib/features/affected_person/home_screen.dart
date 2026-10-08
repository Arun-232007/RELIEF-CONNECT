import 'package:flutter/material.dart';

class AffectedPersonHomeScreen extends StatelessWidget {
  const AffectedPersonHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      // ============================================================
      // APP BAR
      // ============================================================
      appBar: AppBar(
        title: const Text(
          'ReliefConnect',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
        ],
      ),

      // ============================================================
      // BODY
      // ============================================================
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ======================================================
              // GREETING
              // ======================================================

              const Text(
                'Hello 👋',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 5),

              const Text(
                'How can we help you?',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B66),
                ),
              ),

              const SizedBox(height: 25),

              // ======================================================
              // EMERGENCY ASSISTANCE
              // ======================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFCDD2)),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,

                          decoration: const BoxDecoration(
                            color: Color(0xFFE53935),
                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.warning_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),

                        const SizedBox(width: 14),

                        const Expanded(
                          child: Text(
                            'Emergency Assistance',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC62828),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    const Text(
                      'Need urgent help? Create a request and let nearby volunteers know.',
                      style: TextStyle(color: Color(0xFF6D4C41), height: 1.4),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 50,

                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/request-help');
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE53935),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),

                        icon: const Icon(Icons.emergency),

                        label: const Text(
                          'REQUEST HELP',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ======================================================
              // QUICK HELP
              // ======================================================
              const Text(
                'Quick Help',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B66),
                ),
              ),

              const SizedBox(height: 15),

              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),

                children: [
                  // MEDICAL
                  _HelpCard(
                    icon: Icons.medical_services_outlined,
                    title: 'Medical',
                    color: const Color(0xFFE53935),
                    background: const Color(0xFFFFEBEE),

                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/request-help',
                        arguments: 'Medical',
                      );
                    },
                  ),

                  // FOOD
                  _HelpCard(
                    icon: Icons.restaurant_outlined,
                    title: 'Food',
                    color: const Color(0xFFEF6C00),
                    background: const Color(0xFFFFF3E0),

                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/request-help',
                        arguments: 'Food',
                      );
                    },
                  ),

                  // WATER
                  _HelpCard(
                    icon: Icons.water_drop_outlined,
                    title: 'Water',
                    color: const Color(0xFF1976D2),
                    background: const Color(0xFFE3F2FD),

                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/request-help',
                        arguments: 'Water',
                      );
                    },
                  ),

                  // SHELTER
                  _HelpCard(
                    icon: Icons.home_outlined,
                    title: 'Shelter',
                    color: const Color(0xFF7B1FA2),
                    background: const Color(0xFFF3E5F5),

                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/request-help',
                        arguments: 'Shelter',
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ======================================================
              // MY REQUESTS
              // ======================================================
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),

                child: InkWell(
                  borderRadius: BorderRadius.circular(18),

                  onTap: () {
                    Navigator.pushNamed(context, '/my-requests');
                  },

                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFDCE8F5)),
                    ),

                    child: Row(
                      children: [
                        // ICON
                        Container(
                          width: 52,
                          height: 52,

                          decoration: const BoxDecoration(
                            color: Color(0xFFE3F2FD),
                            shape: BoxShape.circle,
                          ),

                          child: const Icon(
                            Icons.assignment_outlined,
                            color: Color(0xFF1976D2),
                            size: 28,
                          ),
                        ),

                        const SizedBox(width: 15),

                        // TEXT
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              Text(
                                'My Requests',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B66),
                                ),
                              ),

                              SizedBox(height: 5),

                              Text(
                                'Track your emergency requests and their status.',
                                style: TextStyle(
                                  color: Colors.grey,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Icon(
                          Icons.chevron_right,
                          color: Color(0xFF1976D2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ======================================================
              // SAFETY INFO
              // ======================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFC8E6C9)),
                ),

                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: Color(0xFF2E7D32),
                    ),

                    SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'Your requests help nearby volunteers understand where assistance is needed.',
                        style: TextStyle(
                          color: Color(0xFF1B5E20),
                          height: 1.4,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// QUICK HELP CARD
// ============================================================

class _HelpCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _HelpCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,

        child: Container(
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),

            border: Border.all(color: const Color(0xFFDCE8F5)),
          ),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                width: 55,
                height: 55,

                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                ),

                child: Icon(icon, color: color, size: 29),
              ),

              const SizedBox(height: 12),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B66),
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Request help',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
