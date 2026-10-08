import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

/// Lets an admin resolve clusters of requests the backend's
/// duplicate_service has flagged as likely referring to the same
/// real-world incident — keeping one canonical request and merging
/// the rest, so volunteers/NGOs aren't dispatched twice.
class DuplicateReviewScreen extends StatefulWidget {
  const DuplicateReviewScreen({super.key});

  @override
  State<DuplicateReviewScreen> createState() => _DuplicateReviewScreenState();
}

class _DuplicateReviewScreenState extends State<DuplicateReviewScreen> {
  final _repo = AdminRepository();
  late Future<List<DuplicateCluster>> _future;
  final Map<String, String> _selectedKeeper = {};
  final Set<String> _resolving = {};

  @override
  void initState() {
    super.initState();
    _future = _repo.getDuplicateClusters();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getDuplicateClusters());
    await _future;
  }

  Future<void> _resolve(DuplicateCluster cluster) async {
    final keeperId =
        _selectedKeeper[cluster.id] ?? cluster.requests.first.id;
    final mergeIds = cluster.requests
        .map((r) => r.id)
        .where((id) => id != keeperId)
        .toList();

    setState(() => _resolving.add(cluster.id));
    try {
      await _repo.resolveDuplicateCluster(
        clusterId: cluster.id,
        keepRequestId: keeperId,
        mergeRequestIds: mergeIds,
      );
      await _refresh();
    } finally {
      if (mounted) setState(() => _resolving.remove(cluster.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Duplicate Review')),
      body: FutureBuilder<List<DuplicateCluster>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Scanning for duplicates...');
          }
          if (snapshot.hasError) {
            return AppErrorWidget(
              message: 'Could not load duplicate clusters.',
              onRetry: _refresh,
            );
          }
          final clusters = snapshot.data ?? [];
          if (clusters.isEmpty) {
            return const Center(
              child: Text('No likely duplicates detected right now.'),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: clusters.length,
              itemBuilder: (context, index) {
                final cluster = clusters[index];
                return _ClusterCard(
                  cluster: cluster,
                  selectedKeeperId:
                      _selectedKeeper[cluster.id] ?? cluster.requests.first.id,
                  onKeeperChanged: (id) =>
                      setState(() => _selectedKeeper[cluster.id] = id),
                  isResolving: _resolving.contains(cluster.id),
                  onResolve: () => _resolve(cluster),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ClusterCard extends StatelessWidget {
  final DuplicateCluster cluster;
  final String selectedKeeperId;
  final ValueChanged<String> onKeeperChanged;
  final bool isResolving;
  final VoidCallback onResolve;

  const _ClusterCard({
    required this.cluster,
    required this.selectedKeeperId,
    required this.onKeeperChanged,
    required this.isResolving,
    required this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${(cluster.similarityScore * 100).toStringAsFixed(0)}% likely '
              'the same incident',
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: Colors.deepOrange),
            ),
            const Divider(),
            for (final r in cluster.requests)
              RadioListTile<String>(
                dense: true,
                value: r.id,
                groupValue: selectedKeeperId,
                onChanged: (v) => v != null ? onKeeperChanged(v) : null,
                title: Text(r.type),
                subtitle: Text(
                  r.description ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: isResolving ? null : onResolve,
                child: isResolving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Keep selected, merge rest'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
