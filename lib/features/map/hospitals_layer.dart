import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/hospital.dart';

/// Builds the marker layer for hospitals / health facilities.
List<Marker> buildHospitalMarkers({
  required List<Hospital> hospitals,
  required void Function(Hospital hospital) onTap,
}) {
  return hospitals.map((h) {
    final bedsLabel =
        h.availableBeds != null ? '\n${h.availableBeds} beds free' : '';
    return Marker(
      point: LatLng(h.location.latitude, h.location.longitude),
      width: 34,
      height: 34,
      child: GestureDetector(
        onTap: () => onTap(h),
        child: Tooltip(
          message: '${h.name}$bedsLabel',
          child: Container(
            decoration: BoxDecoration(
              color: MapConstants.hospitalColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 3, offset: Offset(0, 1)),
              ],
            ),
            child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 16),
          ),
        ),
      ),
    );
  }).toList();
}
