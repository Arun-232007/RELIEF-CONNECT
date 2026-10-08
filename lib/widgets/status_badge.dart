import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final dynamic status;
  final bool compact;

  const StatusBadge({super.key, required this.status, this.compact = false});

  String get _name => status?.name?.toString() ?? status?.toString() ?? 'pending';
  String get _label => switch (_name) {
    'inProgress' || 'in_progress' => 'In Progress',
    'pending' => 'Pending',
    'verified' => 'Verified',
    'assigned' => 'Assigned',
    'resolved' || 'completed' => 'Resolved',
    'rejected' => 'Rejected',
    _ => _name,
  };
  Color get _color => switch (_name) {
    'pending' => Colors.orange,
    'verified' => Colors.blue,
    'assigned' => Colors.indigo,
    'inProgress' || 'in_progress' => Colors.deepOrange,
    'resolved' || 'completed' => Colors.green,
    'rejected' => Colors.red,
    _ => Colors.blueGrey,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(color: _color.withOpacity(.12), borderRadius: BorderRadius.circular(999), border: Border.all(color: _color.withOpacity(.4))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, size: compact ? 8 : 10, color: _color),
        const SizedBox(width: 4),
        Text(_label, style: TextStyle(color: _color, fontSize: compact ? 11 : 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
