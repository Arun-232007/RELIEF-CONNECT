import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import '../../models/relief_request.dart';
import '../../widgets/request_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import 'request_review.dart';

/// Verification queue: every request awaiting an admin decision, newest
/// first. Tapping a card opens the full [RequestReviewScreen].
class PendingRequestsScreen extends StatefulWidget {
  const PendingRequestsScreen({super.key});

  @override
  State<PendingRequestsScreen> createState() => _PendingRequestsScreenState();
}

class _PendingRequestsScreenState extends State<PendingRequestsScreen> {
  final _repo = AdminRepository();
  late Future<List<ReliefRequest>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.getPendingRequests();
  }

  Future<void> _refresh() async {
    setState(() => _future = _repo.getPendingRequests());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pending Verification')),
      body: FutureBuilder<List<ReliefRequest>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading pending requests...');
          }
          if (snapshot.hasError) {
            return AppErrorWidget(
              message: 'Could not load the verification queue.',
              onRetry: _refresh,
            );
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return const Center(
              child: Text('Nothing pending — the queue is clear.'),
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
                  trailing: StatusBadge(status: request.status),
                  onTap: () async {
                    final changed = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) =>
                            RequestReviewScreen(requestId: request.id),
                      ),
                    );
                    if (changed == true) _refresh();
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
