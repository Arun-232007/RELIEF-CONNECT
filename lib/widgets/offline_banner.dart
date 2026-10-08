import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Thin banner shown app-wide when the device has no network connection —
/// important messaging for an offline-first app so users know their
/// actions are being queued rather than silently failing.
///
/// Wrap any screen's body in this widget, or drop it directly under an
/// AppBar. It collapses to zero height when online, so it doesn't shift
/// layout unexpectedly.
class OfflineBanner extends StatefulWidget {
  /// Optional child to render below the banner (e.g. the rest of the
  /// screen). If null, this widget renders just the banner itself.
  final Widget? child;

  const OfflineBanner({super.key, this.child});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _checkInitial();
    Connectivity().onConnectivityChanged.listen((results) {
      final offline =
          results.isEmpty || results.every((r) => r == ConnectivityResult.none);
      if (mounted) setState(() => _isOffline = offline);
    });
  }

  Future<void> _checkInitial() async {
    final results = await Connectivity().checkConnectivity();
    final offline =
        results.isEmpty || results.every((r) => r == ConnectivityResult.none);
    if (mounted) setState(() => _isOffline = offline);
  }

  @override
  Widget build(BuildContext context) {
    final banner = AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: _isOffline
          ? Container(
              width: double.infinity,
              color: const Color(0xFF991B1B),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 14, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    "You're offline — changes will sync when you're back online",
                    style: TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : const SizedBox(width: double.infinity, height: 0),
    );

    if (widget.child == null) return banner;

    return Column(
      children: [
        banner,
        Expanded(child: widget.child!),
      ],
    );
  }
}
