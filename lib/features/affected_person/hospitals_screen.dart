import 'package:flutter/material.dart';

class HospitalsScreen extends StatelessWidget {
  const HospitalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hospitals = [
      {
        'name': 'Government General Hospital',
        'location': 'Coimbatore',
        'distance': '1.5 km',
      },
      {
        'name': 'Emergency Medical Center',
        'location': 'Gandhipuram',
        'distance': '2.3 km',
      },
      {
        'name': 'Community Health Hospital',
        'location': 'RS Puram',
        'distance': '3.1 km',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        title: const Text('Nearby Hospitals'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: hospitals.length,
        itemBuilder: (context, index) {
          final hospital = hospitals[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD9E7F5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFFFEBEE),
                      child: Icon(
                        Icons.local_hospital,
                        color: Color(0xFFD32F2F),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        hospital['name'].toString(),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF163F67),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hospital['location'].toString(),
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const Spacer(),
                    Text(
                      hospital['distance'].toString(),
                      style: const TextStyle(
                        color: Color(0xFF1976D2),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Emergency call feature will be connected soon.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.call),
                    label: const Text('CONTACT'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
