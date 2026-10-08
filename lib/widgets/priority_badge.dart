import 'package:flutter/material.dart';

class PriorityBadge extends StatelessWidget {
  final dynamic priority;
  final bool compact;

  const PriorityBadge({super.key, required this.priority, this.compact = false});

  String get _label {
    final n = priority?.name?.toString() ?? priority?.toString() ?? 'medium';
    return n == 'inProgress' ? 'In Progress' : n[0].toUpperCase() + n.substring(1);
  }

  Color get _color {
    switch (priority?.name?.toString()) {
      case 'low': return Colors.green;
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      default: return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(999)),
      child: Text(_label, style: TextStyle(color: Colors.white, fontSize: compact ? 11 : 12, fontWeight: FontWeight.w700)),
    );
  }
}
