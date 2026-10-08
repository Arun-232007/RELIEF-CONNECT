import 'package:flutter/material.dart';

import '../../widgets/offline_banner.dart';
import '../../widgets/sync_indicator.dart';
import 'pending_requests.dart';
import 'duplicate_review.dart';
import 'priority_screen.dart';
import 'user_management.dart';
import 'create_alert.dart';

/// Administrator dashboard. Admins sit at the centre of ReliefConnect:
/// verifying incoming reports, filtering duplicates, classifying urgency,
/// managing users, and pushing trusted alerts.
class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: SyncIndicator(),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                _AdminTile(
                  icon: Icons.fact_check_outlined,
                  label: 'Pending Requests',
                  color: Colors.orange,
                  onTap: () => _push(context, const PendingRequestsScreen()),
                ),
                _AdminTile(
                  icon: Icons.copy_all_outlined,
                  label: 'Duplicate Review',
                  color: Colors.purple,
                  onTap: () => _push(context, const DuplicateReviewScreen()),
                ),
                _AdminTile(
                  icon: Icons.priority_high,
                  label: 'Priority Queue',
                  color: Colors.red,
                  onTap: () => _push(context, const PriorityScreen()),
                ),
                _AdminTile(
                  icon: Icons.people_outline,
                  label: 'User Management',
                  color: Colors.blue,
                  onTap: () => _push(context, const UserManagementScreen()),
                ),
                _AdminTile(
                  icon: Icons.campaign_outlined,
                  label: 'Create Alert',
                  color: Colors.teal,
                  onTap: () => _push(context, const CreateAlertScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AdminTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
