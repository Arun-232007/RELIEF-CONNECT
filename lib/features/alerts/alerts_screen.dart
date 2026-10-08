import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/models/alert.dart';
import '../../repositories/alert_repository.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/offline_banner.dart';
import 'alert_details.dart';

/// Lists active disaster alerts, newest first, pull-to-refresh, offline
/// aware via [OfflineBanner]. Injects an [AlertRepository] so the caller
/// (app shell / DI setup, owned collectively) controls its lifecycle and
/// base URL configuration.
class AlertsScreen extends StatefulWidget {
  final AlertRepository repository;

  const AlertsScreen({super.key, required this.repository});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late List<DisasterAlert> _alerts;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _alerts = widget.repository.getCachedAlerts();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _alerts.isEmpty;
      _error = null;
    });
    try {
      final alerts = await widget.repository.fetchAlerts();
      if (!mounted) return;
      setState(() {
        _alerts = alerts;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        // Only surface a blocking error if we have nothing cached to show.
        _error = _alerts.isEmpty ? e.toString() : null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: OfflineBanner(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingWidget(message: 'Loading alerts…');
    if (_error != null) return AppErrorWidget(message: _error!, onRetry: _load);
    if (_alerts.isEmpty) {
      return const Center(child: Text('No alerts right now. Stay safe.'));
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _alerts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) => _AlertTile(
          alert: _alerts[i],
          onTap: () async {
            await widget.repository.markAlertRead(_alerts[i].id);
            if (!mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AlertDetailsScreen(
                  alertId: _alerts[i].id,
                  repository: widget.repository,
                ),
              ),
            );
            setState(() {}); // refresh read-state dot after returning
          },
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  final DisasterAlert alert;
  final VoidCallback onTap;

  const _AlertTile({required this.alert, required this.onTap});

  Color get _severityColor => switch (alert.severity) {
        AlertSeverity.critical => const Color(0xFFDC2626),
        AlertSeverity.severe => const Color(0xFFF97316),
        AlertSeverity.warning => const Color(0xFFEAB308),
        AlertSeverity.info => const Color(0xFF3B82F6),
      };

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: _severityColor.withOpacity(0.15),
        child: Icon(Icons.campaign_rounded, color: _severityColor, size: 20),
      ),
      title: Text(
        alert.title,
        style: TextStyle(
          fontWeight: alert.isRead ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      subtitle: Text(
        alert.message,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            DateFormat('MMM d, h:mm a').format(alert.createdAt),
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          if (!alert.isRead) ...[
            const SizedBox(height: 4),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
    );
  }
}
