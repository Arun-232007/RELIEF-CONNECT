import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/shelter.dart';

/// Builds the marker layer for shelters. Markers are dimmed slightly when
/// a shelter is at/near capacity so volunteers can quickly spot where
/// there's still room.
List<Marker> buildShelterMarkers({
  required List<Shelter> shelters,
  required void Function(Shelter shelter) onTap,
}) {
  return shelters.map((s) {
    final full = s.occupancyRatio >= 0.95;
    return Marker(
      point: LatLng(s.location.latitude, s.location.longitude),
      width: 34,
      height: 34,
      child: GestureDetector(
        onTap: () => onTap(s),
        child: Tooltip(
          message: '${s.name}\n${s.occupancy}/${s.capacity} occupied',
          child: Container(
            decoration: BoxDecoration(
              color: full ? Colors.grey : MapConstants.shelterColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
            child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 16),
          ),
        ),
      ),
    );
  }).toList();
}
