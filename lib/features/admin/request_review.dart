import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import '../../models/relief_request.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/priority_badge.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

/// Full detail view of a single request, with the approve / reject
/// verification actions available only to admins.
class RequestReviewScreen extends StatefulWidget {
  final String requestId;

  const RequestReviewScreen({super.key, required this.requestId});

  @override
  State<RequestReviewScreen> createState() => _RequestReviewScreenState();
}

class _RequestReviewScreenState extends State<RequestReviewScreen> {
  final _repo = AdminRepository();
  late Future<ReliefRequest> _future;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _future = _repo.getRequestDetails(widget.requestId);
  }

  Future<void> _decide(bool approve) async {
    if (!approve) {
      final reason = await _promptRejectionReason();
      if (reason == null) return; // cancelled
      await _submitDecision(approve: false, reason: reason);
      return;
    }
    await _submitDecision(approve: true, reason: null);
  }

  Future<String?> _promptRejectionReason() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reason for rejection'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'e.g. duplicate, insufficient detail, spam',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitDecision({
    required bool approve,
    required String? reason,
  }) async {
    setState(() => _submitting = true);
    try {
      await _repo.verifyRequest(
        widget.requestId,
        approve: approve,
        rejectionReason: reason,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not submit decision. It will be queued for sync.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Request')),
      body: FutureBuilder<ReliefRequest>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(message: 'Loading request...');
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return AppErrorWidget(
              message: 'Could not load this request.',
              onRetry: () => setState(() {
                _future = _repo.getRequestDetails(widget.requestId);
              }),
            );
          }
          final request = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  StatusBadge(status: request.status),
                  const SizedBox(width: 8),
                  PriorityBadge(priority: request.priority),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                request.type,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(request.description ?? ''),
              const SizedBox(height: 16),
              _DetailRow(label: 'Requested by', value: request.requesterName),
              _DetailRow(
                label: 'Location',
                value: '${request.latitude}, ${request.longitude}',
              ),
              _DetailRow(
                label: 'Submitted',
                value: request.createdAt.toLocal().toString(),
              ),
              if (request.photoUrls.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Attached photos',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: request.photoUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        request.photoUrls[i],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _submitting ? null : () => _decide(false),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submitting ? null : () => _decide(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
