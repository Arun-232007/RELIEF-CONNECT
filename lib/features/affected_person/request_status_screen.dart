import 'package:flutter/material.dart';

class RequestStatusScreen extends StatelessWidget {
  const RequestStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final arguments = ModalRoute.of(context)?.settings.arguments;

    String requestId = 'RC000';
    String requestType = 'Emergency Assistance';
    String description = 'No description provided';
    String people = '1';
    String priority = 'High';
    String status = 'Submitted';

    if (arguments is Map) {
      requestId = arguments['id']?.toString() ?? requestId;

      requestType =
          arguments['helpType']?.toString() ??
          arguments['type']?.toString() ??
          requestType;

      description = arguments['description']?.toString() ?? description;

      people = arguments['people']?.toString() ?? people;

      priority = arguments['priority']?.toString() ?? priority;

      status = arguments['status']?.toString() ?? status;
    }

    final bool completed = status == 'Completed';
    final bool accepted =
        status == 'Accepted' || status == 'In Progress' || completed;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        title: const Text(
          'Track Status',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Request Status',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173F67),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Track the progress of your relief request.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x18000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Request heading
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: Color(0xFFE3F2FD),
                        child: Icon(
                          Icons.assignment,
                          color: Color(0xFF1976D2),
                          size: 27,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              requestType,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Request #$requestId',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Description
                  _InfoRow(
                    icon: Icons.description_outlined,
                    label: 'Description',
                    value: description,
                  ),

                  const SizedBox(height: 18),

                  // People
                  _InfoRow(
                    icon: Icons.people_outline,
                    label: 'People affected',
                    value: people,
                  ),

                  const SizedBox(height: 18),

                  // Priority
                  _InfoRow(
                    icon: Icons.priority_high,
                    label: 'Priority',
                    value: priority,
                  ),

                  const SizedBox(height: 25),

                  const Divider(),

                  const SizedBox(height: 20),

                  const Text(
                    'Request Progress',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 20),

                  // Step 1
                  _StatusStep(
                    icon: Icons.check_circle,
                    iconColor: Colors.green,
                    title: 'Request Submitted',
                    subtitle: 'Your request has been received.',
                    active: true,
                  ),

                  const SizedBox(height: 18),

                  // Step 2
                  _StatusStep(
                    icon: accepted || completed
                        ? Icons.check_circle
                        : Icons.access_time,
                    iconColor: accepted || completed
                        ? Colors.green
                        : Colors.orange,
                    title: accepted || completed
                        ? 'Volunteer Accepted'
                        : 'Waiting for Volunteer',
                    subtitle: accepted || completed
                        ? 'A volunteer has accepted your request.'
                        : 'A nearby volunteer will respond soon.',
                    active: accepted || completed,
                  ),

                  const SizedBox(height: 18),

                  // Step 3
                  _StatusStep(
                    icon: completed
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    iconColor: completed ? Colors.green : Colors.grey,
                    title: 'Request Completed',
                    subtitle: completed
                        ? 'Your relief request has been completed.'
                        : 'This step will update when assistance is completed.',
                    active: completed,
                  ),

                  const SizedBox(height: 22),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.shield_outlined, color: Color(0xFF1976D2)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your request has been shared securely with available volunteers nearby.',
                            style: TextStyle(
                              color: Color(0xFF245A87),
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/request-history');
                },
                icon: const Icon(Icons.history),
                label: const Text(
                  'VIEW MY REQUESTS',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF1976D2), size: 21),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 4),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusStep extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool active;

  const _StatusStep({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 25),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: active ? iconColor : Colors.black54,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
