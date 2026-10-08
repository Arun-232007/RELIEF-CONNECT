import 'package:flutter/material.dart';

class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({super.key});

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
    final args = ModalRoute.of(context)?.settings.arguments;

    final request = args is Map
        ? Map<String, dynamic>.from(args)
        : <String, dynamic>{};

    final id = request['id']?.toString() ?? 'REQ000';
    final type = request['type']?.toString() ?? 'Help Request';
    final name = request['name']?.toString() ?? 'ReliefConnect User';
    final description = request['description']?.toString() ?? '';
    final location = request['location']?.toString() ?? 'Unknown';
    final priority = request['priority']?.toString() ?? 'Medium';
    final status = request['status']?.toString() ?? 'Pending';
    final date = request['date']?.toString() ?? 'Today';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'Request Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            // =====================================================
            // HEADER CARD
            // =====================================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,

                    decoration: const BoxDecoration(
                      color: Color(0xFFE3F2FD),
                      shape: BoxShape.circle,
                    ),

                    child: Icon(
                      _requestIcon(type),
                      size: 38,
                      color: Color(0xFF1976D2),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    type,
                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B66),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    id,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Badge(text: status, color: _statusColor(status)),

                      const SizedBox(width: 10),

                      _Badge(text: priority, color: _priorityColor(priority)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // =====================================================
            // REQUEST INFORMATION
            // =====================================================
            const Text(
              'Request Information',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B66),
              ),
            ),

            const SizedBox(height: 12),

            _InfoCard(icon: Icons.person_outline, title: 'Name', value: name),

            const SizedBox(height: 10),

            _InfoCard(
              icon: Icons.location_on_outlined,
              title: 'Location',
              value: location,
            ),

            const SizedBox(height: 10),

            _InfoCard(
              icon: Icons.calendar_today_outlined,
              title: 'Date',
              value: date,
            ),

            const SizedBox(height: 20),

            // =====================================================
            // DESCRIPTION
            // =====================================================
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 19,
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
                borderRadius: BorderRadius.circular(16),
              ),

              child: Text(
                description.isEmpty ? 'No description provided.' : description,

                style: const TextStyle(
                  color: Colors.grey,
                  height: 1.5,
                  fontSize: 15,
                ),
              ),
            ),

            const SizedBox(height: 25),

            // =====================================================
            // BACK BUTTON
            // =====================================================
            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },

                icon: const Icon(Icons.arrow_back),

                label: const Text(
                  'BACK TO MY REQUESTS',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// INFO CARD
// ============================================================

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration: const BoxDecoration(
              color: Color(0xFFE3F2FD),
              shape: BoxShape.circle,
            ),

            child: Icon(icon, color: Color(0xFF1976D2)),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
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

// ============================================================
// BADGE
// ============================================================

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),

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
