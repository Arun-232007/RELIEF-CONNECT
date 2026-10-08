import 'package:flutter/material.dart';

import '../../widgets/offline_banner.dart';
import '../../widgets/sync_indicator.dart';
import 'requests.dart';
import 'resources.dart';
import 'allocation.dart';

/// Landing screen for an NGO user. Provides tabbed access to the three
/// core NGO workflows: coordination requests, resource inventory, and
/// allocation history.
class NgoHome extends StatefulWidget {
  const NgoHome({super.key});

  @override
  State<NgoHome> createState() => _NgoHomeState();
}

class _NgoHomeState extends State<NgoHome> {
  int _tabIndex = 0;

  static const _tabs = [
    _NgoTab(icon: Icons.list_alt, label: 'Requests'),
    _NgoTab(icon: Icons.inventory_2_outlined, label: 'Resources'),
    _NgoTab(icon: Icons.handshake_outlined, label: 'Allocations'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NGO Coordination'),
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
            child: IndexedStack(
              index: _tabIndex,
              children: const [
                NgoRequestsScreen(),
                NgoResourcesScreen(),
                NgoAllocationScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}

class _NgoTab {
  final IconData icon;
  final String label;
  const _NgoTab({required this.icon, required this.label});
}
