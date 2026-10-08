import 'package:flutter/material.dart';
import '../core/enums/sync_status.dart';

/// Small icon indicating background sync state, meant to sit in an AppBar
/// action or list item. Purely presentational — feed it a [SyncStatus]
/// from Member 3's sync engine (mobile/lib/services/sync_service.dart)
/// once that's available; a [pendingCount] badge can be shown for queued
/// offline mutations.
class SyncIndicator extends StatelessWidget {
  final SyncStatus status;
  final int pendingCount;
  final VoidCallback? onTap;

  const SyncIndicator({
    super.key,
    this.status = SyncStatus.synced,
    this.pendingCount = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            _icon(),
            if (pendingCount > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  child: Text(
                    '$pendingCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _icon() {
    switch (status) {
      case SyncStatus.pendingSync:
        return const Icon(Icons.cloud_done_outlined, size: 20, color: Colors.grey);
      case SyncStatus.syncing:
        return const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case SyncStatus.synced:
        return const Icon(Icons.cloud_done, size: 20, color: Colors.green);
      case SyncStatus.failed:
        return const Icon(Icons.cloud_off, size: 20, color: Colors.red);
    }
  }
}
