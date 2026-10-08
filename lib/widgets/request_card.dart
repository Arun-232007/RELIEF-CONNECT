import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'status_badge.dart';
import 'priority_badge.dart';

class RequestCard extends StatelessWidget {
  final dynamic request;
  final String? distanceLabel;
  final VoidCallback? onTap;
  final Widget? trailing;

  const RequestCard({super.key, required this.request, this.distanceLabel, this.onTap, this.trailing});

  String get _title {
    try { return request.title?.toString() ?? request.type?.toString() ?? request.category?.toString() ?? 'Relief Request'; } catch (_) { return 'Relief Request'; }
  }
  String get _description => (request.description ?? '').toString();

  @override
  Widget build(BuildContext context) {
    final DateTime createdAt = request.createdAt is DateTime ? request.createdAt : DateTime.now();
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(_title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15), maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              if (trailing != null) trailing! else PriorityBadge(priority: request.priority ?? request.urgency, compact: true),
            ]),
            const SizedBox(height: 6),
            Text(_description, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Row(children: [
              StatusBadge(status: request.status, compact: true),
              const Spacer(),
              if (distanceLabel != null) ...[Icon(Icons.place_outlined, size: 14, color: Colors.grey[600]), const SizedBox(width: 2), Text(distanceLabel!), const SizedBox(width: 10)],
              Icon(Icons.schedule, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 2),
              Text(_timeAgo(createdAt), style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ]),
          ]),
        ),
      ),
    );
  }

  static String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dt);
  }
}
