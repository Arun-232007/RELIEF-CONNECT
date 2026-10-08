import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/relief_centre.dart';

/// Builds the marker layer for relief distribution centres (food, water,
/// supplies).
List<Marker> buildReliefCentreMarkers({
  required List<ReliefCentre> centres,
  required void Function(ReliefCentre centre) onTap,
}) {
  return centres.map((c) {
    return Marker(
      point: LatLng(c.location.latitude, c.location.longitude),
      width: 34,
      height: 34,
      child: GestureDetector(
        onTap: () => onTap(c),
        child: Tooltip(
          message: c.name,
          child: Container(
            decoration: BoxDecoration(
              color: MapConstants.reliefCentreColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
            child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 16),
          ),
        ),
      ),
    );
  }).toList();
}
