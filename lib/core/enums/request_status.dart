import 'package:flutter/material.dart';

enum RequestStatus { pending, verified, assigned, inProgress, resolved, rejected }

extension RequestStatusX on RequestStatus {
  String get value => switch (this) {
        RequestStatus.pending => 'pending',
        RequestStatus.verified => 'verified',
        RequestStatus.assigned => 'assigned',
        RequestStatus.inProgress => 'in_progress',
        RequestStatus.resolved => 'resolved',
        RequestStatus.rejected => 'rejected',
      };

  String get label => switch (this) {
        RequestStatus.pending => 'Pending',
        RequestStatus.verified => 'Verified',
        RequestStatus.assigned => 'Assigned',
        RequestStatus.inProgress => 'In Progress',
        RequestStatus.resolved => 'Resolved',
        RequestStatus.rejected => 'Rejected',
      };

  Color get color => switch (this) {
        RequestStatus.pending => Colors.orange,
        RequestStatus.verified => Colors.blue,
        RequestStatus.assigned => Colors.indigo,
        RequestStatus.inProgress => Colors.deepOrange,
        RequestStatus.resolved => Colors.green,
        RequestStatus.rejected => Colors.red,
      };

  IconData get icon => switch (this) {
        RequestStatus.pending => Icons.hourglass_empty,
        RequestStatus.verified => Icons.verified_outlined,
        RequestStatus.assigned => Icons.assignment_outlined,
        RequestStatus.inProgress => Icons.directions_run,
        RequestStatus.resolved => Icons.check_circle_outline,
        RequestStatus.rejected => Icons.cancel_outlined,
      };
}
