import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/affected_zone.dart';

/// Builds translucent polygon overlays for affected zones, colored by
/// [ZoneSeverity]. Purely presentational — tap handling for zones is
/// intentionally omitted since zones are informational/read-only for
/// most roles (admins edit them from the admin screens, owned by Member 5).
List<Polygon> buildAffectedZonePolygons(List<AffectedZone> zones) {
  return zones.map((z) {
    final color = switch (z.severity) {
      ZoneSeverity.severe => MapConstants.zoneSevereColor,
      ZoneSeverity.moderate => MapConstants.zoneModerateColor,
      ZoneSeverity.mild => MapConstants.zoneMildColor,
    };

    return Polygon(
      points: z.boundary
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList(),
      color: color,
      borderColor: color.withOpacity(1.0),
      borderStrokeWidth: 2,
      label: z.name,
    );
  }).toList();
}
