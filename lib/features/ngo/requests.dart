import 'package:flutter/material.dart';

import '../../repositories/ngo_repository.dart';
import '../../models/relief_request.dart';
import '../../core/enums/priority.dart';
import '../../widgets/request_card.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import 'allocation.dart';

/// Coordination view: every admin-verified request relevant to NGOs,
/// filterable by zone and priority, so effort isn't duplicated across
/// organisations responding to the same incident.
class NgoRequestsScreen extends StatefulWidget {
  const NgoRequestsScreen({super.key});

  @override
  State<NgoRequestsScreen> createState() => _NgoRequestsScreenState();
}

class _NgoRequestsScreenState extends State<NgoRequestsScreen> {
  final _repo = NgoRepository();

  late Future<List<ReliefRequest>> _future;
  Priority? _priorityFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _repo.getCoordinationRequests(
      priorityFilter: _priorityFilter?.name,
    );
  }

  Future<void> _refresh() async {
    setState(_load);
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFilterBar(),
        Expanded(
          child: FutureBuilder<List<ReliefRequest>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LoadingWidget(message: 'Loading requests...');
              }
              if (snapshot.hasError) {
                return AppErrorWidget(
                  message: 'Could not load requests.',
                  onRetry: _refresh,
                );
              }
              final requests = snapshot.data ?? [];
              if (requests.isEmpty) {
                return const Center(
                  child: Text('No requests match this filter yet.'),
                );
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return RequestCard(
                      request: request,
                      trailing: PriorityBadge(priority: request.priority),
                      onTap: () => _openAllocationSheet(request),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: _priorityFilter == null,
            onSelected: (_) => setState(() {
              _priorityFilter = null;
              _load();
            }),
          ),
          for (final p in Priority.values)
            ChoiceChip(
              label: Text(p.name),
              selected: _priorityFilter == p,
              onSelected: (_) => setState(() {
                _priorityFilter = p;
                _load();
              }),
            ),
        ],
      ),
    );
  }

  void _openAllocationSheet(ReliefRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AllocationSheet(request: request),
    );
  }
}
