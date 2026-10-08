import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Constants scoped to Member 4's map & alerts feature. General app-wide
/// constants (API base URL, etc.) are owned by Member 2 in
/// mobile/lib/core/constants/api_constants.dart / app_constants.dart —
/// import those instead once merged, and drop MapConstants.apiBaseUrl.
class MapConstants {
  MapConstants._();

  /// OSM raster tiles — good default for an offline-first app since tiles
  /// can be cached to disk via flutter_map_cache as the user pans around
  /// areas with connectivity.
  static const String tileUrlTemplate =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String tileUserAgent = 'com.reliefconnect.app';

  static const double defaultZoom = 13.0;
  static const double minZoom = 4.0;
  static const double maxZoom = 18.0;

  /// Fallback map center used before the user's location is known
  /// (Chennai, since that's this deployment's default region — change
  /// per-deployment as needed).
  static const LatLng fallbackCenter = LatLng(13.0827, 80.2707);

  // Marker/overlay colors
  static const Color shelterColor = Color(0xFF2563EB);
  static const Color hospitalColor = Color(0xFFDC2626);
  static const Color reliefCentreColor = Color(0xFF16A34A);
  static const Color blockedRoadColor = Color(0xFFB91C1C);

  static const Color zoneSevereColor = Color(0x66DC2626); // translucent red
  static const Color zoneModerateColor = Color(0x66F97316); // translucent orange
  static const Color zoneMildColor = Color(0x66EAB308); // translucent yellow
}
