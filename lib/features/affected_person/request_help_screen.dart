import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import 'request_provider.dart';

class RequestHelpScreen extends StatefulWidget {
  const RequestHelpScreen({super.key});

  @override
  State<RequestHelpScreen> createState() => _RequestHelpScreenState();
}

class _RequestHelpScreenState extends State<RequestHelpScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();

  String helpType = 'Medical';
  String priority = 'Medium';

  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();

    // Get registered user's details automatically.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;

      if (user != null) {
        nameController.text = user.name;
        locationController.text = user.location ?? '';
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final requestProvider = context.read<RequestProvider>();

    await requestProvider.addRequest(
      name: nameController.text.trim(),
      location: locationController.text.trim(),
      type: helpType,
      priority: priority,
      description: descriptionController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Help request submitted successfully!'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        '/my-requests',
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),

      appBar: AppBar(
        title: const Text(
          'Request Help',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Request Emergency Assistance',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B66),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Tell us what help you need and where you need it.',
                  style: TextStyle(color: Colors.grey, height: 1.4),
                ),

                const SizedBox(height: 28),

                // NAME
                const Text(
                  'Name',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.words,

                  decoration: InputDecoration(
                    hintText: 'Enter your name',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your name';
                    }

                    if (value.trim().length < 2) {
                      return 'Enter a valid name';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // LOCATION
                const Text(
                  'Location',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: locationController,
                  textCapitalization: TextCapitalization.words,

                  decoration: InputDecoration(
                    hintText: 'Your registered location',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    suffixIcon: const Icon(
                      Icons.check_circle_outline,
                      color: Color(0xFF2E7D32),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your location';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 10),

                const Text(
                  'This location is taken from your registered account.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),

                const SizedBox(height: 18),

                // HELP TYPE
                const Text(
                  'Help Type',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: helpType,

                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.volunteer_activism_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  items: const [
                    DropdownMenuItem(
                      value: 'Medical',
                      child: Text('Medical Assistance'),
                    ),
                    DropdownMenuItem(
                      value: 'Food',
                      child: Text('Food Assistance'),
                    ),
                    DropdownMenuItem(
                      value: 'Shelter',
                      child: Text('Shelter Assistance'),
                    ),
                    DropdownMenuItem(
                      value: 'Volunteer',
                      child: Text('Volunteer Assistance'),
                    ),
                    DropdownMenuItem(
                      value: 'Emergency',
                      child: Text('Emergency Assistance'),
                    ),
                  ],

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      helpType = value;
                    });
                  },
                ),

                const SizedBox(height: 18),

                // PRIORITY
                const Text(
                  'Priority',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: priority,

                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.priority_high),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  items: const [
                    DropdownMenuItem(value: 'High', child: Text('High')),
                    DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'Low', child: Text('Low')),
                  ],

                  onChanged: (value) {
                    if (value == null) return;

                    setState(() {
                      priority = value;
                    });
                  },
                ),

                const SizedBox(height: 18),

                // DESCRIPTION
                const Text(
                  'Description',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: descriptionController,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,

                  decoration: InputDecoration(
                    hintText: 'Describe the help you need...',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 70),
                      child: Icon(Icons.description_outlined),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Describe the help you need';
                    }

                    if (value.trim().length < 5) {
                      return 'Please provide more details';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 28),

                // SUBMIT
                SizedBox(
                  width: double.infinity,
                  height: 54,

                  child: ElevatedButton.icon(
                    onPressed: isSubmitting ? null : _submitRequest,

                    icon: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send),

                    label: Text(
                      isSubmitting ? 'SUBMITTING...' : 'SUBMIT REQUEST',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // GO BACK
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: OutlinedButton.icon(
                    onPressed: isSubmitting
                        ? null
                        : () {
                            Navigator.pop(context);
                          },

                    icon: const Icon(Icons.arrow_back),

                    label: const Text(
                      'GO BACK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // INFO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Icon(Icons.info_outline, color: Color(0xFF1976D2)),

                      SizedBox(width: 10),

                      Expanded(
                        child: Text(
                          'Your registered location will be used for this emergency request so nearby volunteers can respond quickly.',
                          style: TextStyle(
                            color: Color(0xFF173B66),
                            height: 1.4,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
