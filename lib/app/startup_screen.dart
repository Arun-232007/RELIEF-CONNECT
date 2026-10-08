import 'package:flutter/material.dart';

class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key});

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5F9FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: Color(0xFF1976D2),
              child: Icon(
                Icons.volunteer_activism,
                color: Colors.white,
                size: 42,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'ReliefConnect',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B66),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Connect. Help. Recover.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            SizedBox(height: 30),
            CircularProgressIndicator(color: Color(0xFF1976D2)),
          ],
        ),
      ),
    );
  }
}
