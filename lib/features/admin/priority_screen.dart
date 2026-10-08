import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import '../../core/enums/priority.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

/// Requests ordered by the AI/priority pipeline's urgency score, with a
/// manual override so an admin can always have the final say over the
/// model's suggestion.
class PriorityScreen extends StatefulWidget {
  const PriorityScreen({super.key});

  @override
  State<PriorityScreen> createState() => _PriorityScreenState();
}

class _PriorityScreenState extends State<PriorityScreen> {
  final _repo = AdminRepository();
  late Future<List<PriorityScoredRequest>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getPriorityQueue();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getPriorityQueue());
    await _future;
  }

  Future<void> _override(PriorityScoredRequest item) async {
    final choice = await showModalBottomSheet<Priority>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final p in Priority.values)
              ListTile(
                leading: PriorityBadge(priority: p),
                title: Text('Set priority to ${p.name}'),
                onTap: () => Navigator.of(context).pop(p),
              ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    await _repo.overridePriority(item.request.id, choice);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Priority Queue')),
      body: FutureBuilder<List<PriorityScoredRequest>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Scoring requests...');
          }
          if (snapshot.hasError) {
            return AppErrorWidget(
              message: 'Could not load the priority queue.',
              onRetry: _refresh,
            );
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(child: Text('No requests to prioritize.'));
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          _scoreColor(item.score).withOpacity(0.15),
                      foregroundColor: _scoreColor(item.score),
                      child: Text(item.score.toStringAsFixed(0)),
                    ),
                    title: Text(item.request.type),
                    subtitle: Text(
                      item.request.description ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        PriorityBadge(priority: item.suggestedPriority),
                        TextButton(
                          onPressed: () => _override(item),
                          child: const Text('Override'),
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

  Color _scoreColor(double score) {
    if (score >= 75) return Colors.red;
    if (score >= 45) return Colors.orange;
    return Colors.green;
  }
}
