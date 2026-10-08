import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/affected_zone.dart';
import '../../core/models/blocked_road.dart';
import '../../core/models/hospital.dart';
import '../../core/models/relief_centre.dart';
import '../../core/models/relief_request.dart';
import '../../core/models/shelter.dart';
import '../../services/location_service.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/request_card.dart';
import 'affected_zones_layer.dart';
import 'blocked_roads_layer.dart';
import 'hospitals_layer.dart';
import 'relief_centres_layer.dart';
import 'request_markers.dart';
import 'shelters_layer.dart';

enum _MapLayer { requests, shelters, hospitals, reliefCentres, zones, roads }

/// Main disaster map screen: combines relief requests, shelters,
/// hospitals, relief centres, affected zones, and blocked roads on a
/// single flutter_map, with toggleable layers and a "center on me" button.
///
/// This widget takes all its data as plain lists rather than owning any
/// repository/fetch logic itself, so it stays decoupled from exactly how
/// each data source is loaded (live API, offline DB via Member 3, mock
/// data for the demo). Wire it up in the app shell with whatever state
/// management the team settles on.
class DisasterMap extends StatefulWidget {
  final List<ReliefRequest> requests;
  final List<Shelter> shelters;
  final List<Hospital> hospitals;
  final List<ReliefCentre> reliefCentres;
  final List<AffectedZone> affectedZones;
  final List<BlockedRoad> blockedRoads;

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  const DisasterMap({
    super.key,
    this.requests = const [],
    this.shelters = const [],
    this.hospitals = const [],
    this.reliefCentres = const [],
    this.affectedZones = const [],
    this.blockedRoads = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  @override
  State<DisasterMap> createState() => _DisasterMapState();
}

class _DisasterMapState extends State<DisasterMap> {
  final _mapController = MapController();
  final _locationService = LocationService();

  final Set<_MapLayer> _visibleLayers = _MapLayer.values.toSet();
  LatLng? _myLocation;
  bool _locatingMe = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.errorMessage != null) {
      return AppErrorWidget(message: widget.errorMessage!, onRetry: widget.onRetry);
    }

    return OfflineBanner(
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: MapConstants.fallbackCenter,
              initialZoom: MapConstants.defaultZoom,
              minZoom: MapConstants.minZoom,
              maxZoom: MapConstants.maxZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: MapConstants.tileUrlTemplate,
                userAgentPackageName: MapConstants.tileUserAgent,
                // NOTE: for true offline-first tile access, swap this for a
                // TileProvider backed by flutter_map_cache (already a
                // dependency) so previously-viewed tiles load without a
                // connection. Left as the default network provider here to
                // keep this file focused on layer composition.
              ),
              if (_visibleLayers.contains(_MapLayer.zones))
                PolygonLayer(polygons: buildAffectedZonePolygons(widget.affectedZones)),
              if (_visibleLayers.contains(_MapLayer.roads))
                PolylineLayer(polylines: buildBlockedRoadPolylines(widget.blockedRoads)),
              if (_visibleLayers.contains(_MapLayer.shelters))
                MarkerLayer(
                  markers: buildShelterMarkers(
                    shelters: widget.shelters,
                    onTap: (s) => _showPoiSheet(title: s.name, subtitle:
                        '${s.occupancy}/${s.capacity} occupied${s.contactPhone != null ? '\n${s.contactPhone}' : ''}'),
                  ),
                ),
              if (_visibleLayers.contains(_MapLayer.hospitals))
                MarkerLayer(
                  markers: buildHospitalMarkers(
                    hospitals: widget.hospitals,
                    onTap: (h) => _showPoiSheet(
                      title: h.name,
                      subtitle: [
                        if (h.availableBeds != null) '${h.availableBeds} beds available',
                        if (h.contactPhone != null) h.contactPhone!,
                      ].join('\n'),
                    ),
                  ),
                ),
              if (_visibleLayers.contains(_MapLayer.reliefCentres))
                MarkerLayer(
                  markers: buildReliefCentreMarkers(
                    centres: widget.reliefCentres,
                    onTap: (c) => _showPoiSheet(
                      title: c.name,
                      subtitle: c.resourcesAvailable.join(', '),
                    ),
                  ),
                ),
              if (_visibleLayers.contains(_MapLayer.requests))
                MarkerLayer(
                  markers: buildRequestMarkers(
                    requests: widget.requests,
                    onTap: _showRequestSheet,
                  ),
                ),
              if (_myLocation != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _myLocation!,
                    width: 20,
                    height: 20,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
                      ),
                    ),
                  ),
                ]),
            ],
          ),
          Positioned(top: 12, left: 12, right: 12, child: _LayerToggleBar(
            visibleLayers: _visibleLayers,
            onToggle: (layer) => setState(() {
              _visibleLayers.contains(layer)
                  ? _visibleLayers.remove(layer)
                  : _visibleLayers.add(layer);
            }),
          )),
          Positioned(
            bottom: 20,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'center_on_me',
              onPressed: _locatingMe ? null : _centerOnMe,
              child: _locatingMe
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _centerOnMe() async {
    setState(() => _locatingMe = true);
    try {
      final geo.Position pos = await _locationService.getCurrentLocation();
      final latLng = LatLng(pos.latitude, pos.longitude);
      setState(() => _myLocation = latLng);
      _mapController.move(latLng, MapConstants.defaultZoom);
    } on LocationServiceException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not get your location. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _locatingMe = false);
    }
  }

  void _showRequestSheet(ReliefRequest request) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: RequestCard(request: request),
      ),
    );
  }

  void _showPoiSheet({required String title, required String subtitle}) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (subtitle.isNotEmpty) Text(subtitle, style: TextStyle(color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }
}

class _LayerToggleBar extends StatelessWidget {
  final Set<_MapLayer> visibleLayers;
  final void Function(_MapLayer) onToggle;

  const _LayerToggleBar({required this.visibleLayers, required this.onToggle});

  static const _labels = {
    _MapLayer.requests: ('Requests', Icons.warning_rounded),
    _MapLayer.shelters: ('Shelters', Icons.home_work_rounded),
    _MapLayer.hospitals: ('Hospitals', Icons.local_hospital_rounded),
    _MapLayer.reliefCentres: ('Relief centres', Icons.inventory_2_rounded),
    _MapLayer.zones: ('Affected zones', Icons.crop_free_rounded),
    _MapLayer.roads: ('Blocked roads', Icons.block_rounded),
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _MapLayer.values.map((layer) {
          final (label, icon) = _labels[layer]!;
          final isOn = visibleLayers.contains(layer);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(label, style: const TextStyle(fontSize: 12)),
              avatar: Icon(icon, size: 16, color: isOn ? Colors.white : Colors.grey[700]),
              selected: isOn,
              onSelected: (_) => onToggle(layer),
              selectedColor: Theme.of(context).colorScheme.primary,
              labelStyle: TextStyle(color: isOn ? Colors.white : Colors.black87),
              backgroundColor: Colors.white,
              elevation: 2,
            ),
          );
        }).toList(),
      ),
    );
  }
}
