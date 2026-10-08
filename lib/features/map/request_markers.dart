import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/models/relief_request.dart';
import '../../core/enums/priority.dart';
/// Builds the marker layer for active relief requests. Markers are colored
/// and sized by [ReliefRequest.priority] so the most urgent requests stand
/// out at a glance.
///
/// [onTap] is called with the tapped request — disaster_map.dart wires
/// this to open a bottom sheet with RequestCard + more detail.
List<Marker> buildRequestMarkers({
  required List<ReliefRequest> requests,
  required void Function(ReliefRequest request) onTap,
}) {
  return requests.map((r) {
    final size = 24.0 + (3 - r.priority.weight) * 4; // critical = biggest
    return Marker(
      point: LatLng(r.location.latitude, r.location.longitude),
      width: size + 8,
      height: size + 8,
      child: GestureDetector(
        onTap: () => onTap(r),
        child: Tooltip(
          message: r.title,
          child: Container(
            decoration: BoxDecoration(
              color: r.priority.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
            child: Icon(Icons.warning_rounded, color: Colors.white, size: size * 0.55),
          ),
        ),
      ),
    );
  }).toList();
}
