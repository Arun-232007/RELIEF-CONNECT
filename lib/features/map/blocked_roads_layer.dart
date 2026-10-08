import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/blocked_road.dart';

/// Builds dashed polylines marking blocked/impassable roads. Verified
/// reports render solid; unverified (volunteer-reported, not yet
/// confirmed) render with lower opacity so users can weigh confidence.
List<Polyline> buildBlockedRoadPolylines(List<BlockedRoad> roads) {
  return roads.map((r) {
    return Polyline(
      points: r.points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
      // Unverified (not yet confirmed) reports render lighter so users can
      // weigh confidence at a glance. NOTE: if the team upgrades
      // flutter_map to a version supporting `pattern`/`StrokePattern`,
      // swap this opacity trick for an actual dashed line on unverified
      // roads for an even clearer visual distinction.
      color: MapConstants.blockedRoadColor.withOpacity(r.verified ? 1.0 : 0.5),
      strokeWidth: 4,
    );
  }).toList();
}
