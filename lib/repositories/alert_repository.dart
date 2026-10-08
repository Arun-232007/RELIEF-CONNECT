import 'dart:convert';
import 'package:http/http.dart' as http;

import '../core/models/alert.dart';

/// Fetches disaster alerts from the backend (backend/app/api/alerts.py,
/// services/alert_service.py) with an in-memory cache so the alerts screen
/// still has something to show when offline.
///
/// NOTE on integration: Member 3 owns the offline SQLite/Drift layer
/// (mobile/lib/database/...). Once that's in, replace [_cache] and
/// [_readCache]/[_writeCache] below with real DAO calls (e.g.
/// `AlertDao.getAll()` / `AlertDao.upsertAll()`) so alerts survive app
/// restarts, not just the current session. The public method signatures
/// here are written so that swap shouldn't touch calling code.
class AlertRepository {
  AlertRepository({
    http.Client? client,
    String baseUrl = 'http://10.193.88.65:8000', // TODO: replace
    // with Member 2's ApiConstants.baseUrl once merged.
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl;

  final http.Client _client;
  final String _baseUrl;

  List<DisasterAlert> _cache = [];

  /// Returns cached alerts immediately (may be empty), and refreshes from
  /// the network in the background. UI should render [getCachedAlerts]
  /// first, then call [fetchAlerts] and rebuild on success.
  List<DisasterAlert> getCachedAlerts() => List.unmodifiable(_cache);

  /// Seeds the in-memory cache directly — used by the standalone demo
  /// (demo/main.dart) to show sample alerts without a live backend, and
  /// by Member 3's future offline-DB integration to hydrate from disk on
  /// startup before the first network refresh completes.
  void seedCache(List<DisasterAlert> alerts) {
    _cache = List.of(alerts)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Fetches the current alert list from the backend. Throws
  /// [AlertRepositoryException] on failure — callers should fall back to
  /// [getCachedAlerts] and show an offline banner rather than a blocking
  /// error, since alerts are safety-critical.
  Future<List<DisasterAlert>> fetchAlerts() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/api/alerts'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        throw AlertRepositoryException(
          'Server returned ${response.statusCode} while fetching alerts.',
        );
      }

      final body = jsonDecode(response.body) as List;
      final alerts = body
          .map((e) => DisasterAlert.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _cache = alerts;
      return _cache;
    } catch (e) {
      throw AlertRepositoryException(
        'Could not refresh alerts: $e',
        cause: e,
      );
    }
  }

  /// Fetches a single alert by id, falling back to the cache if the
  /// network call fails so the details screen still works offline for
  /// anything already loaded on the list screen.
  Future<DisasterAlert> fetchAlertById(String id) async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/api/alerts/$id'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        throw AlertRepositoryException(
          'Server returned ${response.statusCode} while fetching alert $id.',
        );
      }

      return DisasterAlert.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } catch (e) {
      final cached = _cache.where((a) => a.id == id).toList();
      if (cached.isNotEmpty) return cached.first;
      throw AlertRepositoryException(
        'Could not load alert $id and no cached copy is available: $e',
        cause: e,
      );
    }
  }

  /// Marks an alert as read locally (optimistic) and best-effort syncs to
  /// the backend. If the network call fails, the local read-state still
  /// sticks — Member 3's sync engine should pick this up as a queued
  /// mutation once wired in (see class doc above).
  Future<void> markAlertRead(String id) async {
    _cache = _cache
        .map((a) => a.id == id ? a.copyWith(isRead: true) : a)
        .toList();

    try {
      await _client
          .post(Uri.parse('$_baseUrl/api/alerts/$id/read'))
          .timeout(const Duration(seconds: 8));
    } catch (_) {
      // Swallowed intentionally: local state already updated, and this
      // mutation should be queued for retry by the sync engine
      // (sync_service.dart / sync_queue_table.dart, owned by Member 3)
      // once that integration point exists. See TODO in class doc.
    }
  }

  void dispose() => _client.close();
}

class AlertRepositoryException implements Exception {
  final String message;
  final Object? cause;
  const AlertRepositoryException(this.message, {this.cause});

  @override
  String toString() => message;
}
