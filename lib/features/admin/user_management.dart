import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import '../../models/user.dart';
import '../../core/enums/user_role.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

/// Lets an admin browse users by role, deactivate accounts (e.g. a
/// volunteer who has left the area), and correct misassigned roles.
class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _repo = AdminRepository();
  late Future<List<User>> _future;
  UserRole? _roleFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _repo.getUsers(roleFilter: _roleFilter);
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  Future<void> _toggleActive(User user) async {
    await _repo.setUserActive(user.id, !user.isActive);
    await _refresh();
  }

  Future<void> _changeRole(User user) async {
    final role = await showModalBottomSheet<UserRole>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in UserRole.values)
              ListTile(
                title: Text(r.name),
                trailing: r == user.role ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(context).pop(r),
              ),
          ],
        ),
      ),
    );
    if (role == null || role == user.role) return;
    await _repo.setUserRole(user.id, role);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _roleFilter == null,
                  onSelected: (_) => setState(() {
                    _roleFilter = null;
                    _load();
                  }),
                ),
                for (final r in UserRole.values)
                  ChoiceChip(
                    label: Text(r.name),
                    selected: _roleFilter == r,
                    onSelected: (_) => setState(() {
                      _roleFilter = r;
                      _load();
                    }),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: FutureBuilder<List<User>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading users...');
          }
          if (snapshot.hasError) {
            return AppErrorWidget(
              message: 'Could not load users.',
              onRetry: _refresh,
            );
          }
          final users = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : '?',
                      ),
                    ),
                    title: Text(user.name),
                    subtitle: Text('${user.role.name} • ${user.phone}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => _changeRole(user),
                          child: const Text('Role'),
                        ),
                        Switch(
                          value: user.isActive,
                          onChanged: (_) => _toggleActive(user),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
