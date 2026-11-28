import 'package:material_ui/material_ui.dart';
import '../config/theme.dart';

enum SyncStatus {
  liveSynced,
  demoMode,
  synchronizing,
  failed,
  offline,
}

class SyncStatusChip extends StatelessWidget {
  final SyncStatus status;
  final DateTime? lastUpdated;
  final VoidCallback? onRetry;

  const SyncStatusChip({
    super.key,
    required this.status,
    this.lastUpdated,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      SyncStatus.liveSynced => (
          'Live Server Sync',
          AppTheme.success,
          Icons.cloud_done_outlined,
        ),
      SyncStatus.demoMode => (
          'Demo Mode (Shared Local)',
          AppTheme.warning,
          Icons.storage_outlined,
        ),
      SyncStatus.synchronizing => (
          'Synchronizing...',
          AppTheme.accent,
          Icons.sync_rounded,
        ),
      SyncStatus.failed => (
          'Synchronization Failed',
          AppTheme.error,
          Icons.error_outline_rounded,
        ),
      SyncStatus.offline => (
          'Offline',
          AppTheme.mutedText,
          Icons.cloud_off_outlined,
        ),
    };

    final timeLabel = lastUpdated != null
        ? ' • ${lastUpdated!.hour.toString().padLeft(2, '0')}:${lastUpdated!.minute.toString().padLeft(2, '0')}'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '$label$timeLabel',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          if ((status == SyncStatus.failed || status == SyncStatus.offline) &&
              onRetry != null)
            InkWell(
              onTap: onRetry,
              child: Text(
                'Retry',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
