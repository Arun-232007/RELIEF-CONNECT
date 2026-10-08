import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Thin wrapper around `connectivity_plus` that the rest of the app
/// (widgets, SyncService, repositories) can depend on instead of the
/// plugin directly. Centralizing this in one place means the
/// "are we online right now" question is answered the same way
/// everywhere, and the offline-banner / sync-indicator widgets and
/// SyncService all react to the same stream.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  final _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  /// Emits `true` when the device gains connectivity, `false` when it
  /// loses it. Does not de-duplicate consecutive identical values
  /// upstream, so this stream can and should be used with something
  /// like `.distinct()` by listeners that only care about transitions.
  Stream<bool> get onStatusChange => _controller.stream;

  Future<void> start() async {
    final initial = await _connectivity.checkConnectivity();
    _isOnline = _hasConnection(initial);
    _controller.add(_isOnline);

    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = _hasConnection(results);
      if (online == _isOnline) return;
      _isOnline = online;
      _controller.add(_isOnline);
    });
  }

  Future<bool> checkNow() async {
    final result = await _connectivity.checkConnectivity();
    _isOnline = _hasConnection(result);
    return _isOnline;
  }

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }
}
