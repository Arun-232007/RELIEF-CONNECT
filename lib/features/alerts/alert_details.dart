import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/map_constants.dart';
import '../../core/models/alert.dart';
import '../../repositories/alert_repository.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/loading_widget.dart';

/// Full-detail view for a single alert, including a small map preview when
/// the alert has an associated location.
class AlertDetailsScreen extends StatefulWidget {
  final String alertId;
  final AlertRepository repository;

  const AlertDetailsScreen({
    super.key,
    required this.alertId,
    required this.repository,
  });

  @override
  State<AlertDetailsScreen> createState() => _AlertDetailsScreenState();
}

class _AlertDetailsScreenState extends State<AlertDetailsScreen> {
  DisasterAlert? _alert;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final alert = await widget.repository.fetchAlertById(widget.alertId);
      if (!mounted) return;
      setState(() => _alert = alert);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    }
  }

  Color _severityColor(AlertSeverity s) => switch (s) {
        AlertSeverity.critical => const Color(0xFFDC2626),
        AlertSeverity.severe => const Color(0xFFF97316),
        AlertSeverity.warning => const Color(0xFFEAB308),
        AlertSeverity.info => const Color(0xFF3B82F6),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alert')),
      body: _error != null
          ? AppErrorWidget(message: _error!, onRetry: _load)
          : _alert == null
              ? const LoadingWidget(message: 'Loading alert…')
              : _buildDetails(_alert!),
    );
  }

  Widget _buildDetails(DisasterAlert alert) {
    final color = _severityColor(alert.severity);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                alert.severity.label.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const Spacer(),
            Text(
              DateFormat('MMM d, h:mm a').format(alert.createdAt),
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          alert.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(alert.message, style: const TextStyle(fontSize: 15, height: 1.4)),
        if (alert.expiresAt != null) ...[
          const SizedBox(height: 14),
          Text(
            alert.isExpired
                ? 'Expired ${DateFormat('MMM d, h:mm a').format(alert.expiresAt!)}'
                : 'Active until ${DateFormat('MMM d, h:mm a').format(alert.expiresAt!)}',
            style: TextStyle(
              color: alert.isExpired ? Colors.grey : Colors.orange[800],
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        if (alert.location != null) ...[
          const SizedBox(height: 20),
          const Text('Affected area', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 200,
              child: IgnorePointer(
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter:
                        LatLng(alert.location!.latitude, alert.location!.longitude),
                    initialZoom: 13,
                    interactionOptions:
                        const InteractionOptions(flags: InteractiveFlag.none),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: MapConstants.tileUrlTemplate,
                      userAgentPackageName: MapConstants.tileUserAgent,
                    ),
                    MarkerLayer(markers: [
                      Marker(
                        point: LatLng(
                          alert.location!.latitude,
                          alert.location!.longitude,
                        ),
                        width: 34,
                        height: 34,
                        child: Icon(Icons.location_on, color: color, size: 34),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
