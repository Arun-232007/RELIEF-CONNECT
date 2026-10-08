import 'package:flutter/material.dart';

class NearbyScreen extends StatelessWidget {
  const NearbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final places = [
      {
        'name': 'Relief Support Center',
        'type': 'Emergency Support',
        'distance': '0.8 km',
        'icon': Icons.volunteer_activism,
      },
      {
        'name': 'Community Food Center',
        'type': 'Food Distribution',
        'distance': '1.2 km',
        'icon': Icons.restaurant,
      },
      {
        'name': 'Medical Help Point',
        'type': 'Medical Assistance',
        'distance': '1.7 km',
        'icon': Icons.local_hospital,
      },
      {
        'name': 'Temporary Shelter',
        'type': 'Shelter',
        'distance': '2.1 km',
        'icon': Icons.home,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        title: const Text('Nearby Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_on, color: Color(0xFF1976D2), size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Support services available near your location.',
                    style: TextStyle(
                      color: Color(0xFF163F67),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Available Nearby',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF163F67),
            ),
          ),

          const SizedBox(height: 12),

          ...places.map(
            (place) => Container(
              margin: const EdgeInsets.only(bottom: 13),
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD9E7F5)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: const Color(0xFFE3F2FD),
                    child: Icon(
                      place['icon'] as IconData,
                      color: const Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place['name'].toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF163F67),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          place['type'].toString(),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    place['distance'].toString(),
                    style: const TextStyle(
                      color: Color(0xFF1976D2),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
