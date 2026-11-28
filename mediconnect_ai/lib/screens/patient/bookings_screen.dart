import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/theme.dart';
import '../../models/appointment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/status_badge.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  void _showQrPass(BuildContext context, AppointmentModel appt) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Appointment Pass • ${appt.tokenNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 200,
              height: 200,
              child: QrImageView(
                data: appt.qrPayload,
                version: QrVersions.auto,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              appt.doctorName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text('${DateFormat('dd MMM yyyy').format(appt.dateTime)} • ${appt.slotLabel}'),
            Text(
              'ID: ${appt.id}',
              style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProv = context.watch<BookingProvider>();
    final isLive = context.watch<AuthProvider>().isLiveBackend;
    final upcoming = bookingProv.upcomingAppointments;
    final history = bookingProv.historyAppointments;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _AppointmentsList(
              items: upcoming,
              emptyText: 'No upcoming appointments.',
              onShowQr: (a) => _showQrPass(context, a),
              onCancel: (id) =>
                  bookingProv.cancelAppointment(id, isLive: isLive),
              onReschedule: (id) =>
                  bookingProv.rescheduleAppointment(id, '05:30 PM'),
            ),
            _AppointmentsList(
              items: history,
              emptyText: 'No past appointments yet.',
              onShowQr: (a) => _showQrPass(context, a),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentsList extends StatelessWidget {
  final List<AppointmentModel> items;
  final String emptyText;
  final void Function(AppointmentModel) onShowQr;
  final void Function(String)? onCancel;
  final void Function(String)? onReschedule;

  const _AppointmentsList({
    required this.items,
    required this.emptyText,
    required this.onShowQr,
    this.onCancel,
    this.onReschedule,
  });

  Color _statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.confirmed:
      case AppointmentStatus.checkedIn:
        return AppTheme.success;
      case AppointmentStatus.rescheduled:
        return AppTheme.accent;
      case AppointmentStatus.completed:
        return AppTheme.primary;
      case AppointmentStatus.cancelled:
        return AppTheme.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Text(emptyText));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final appt = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: appt.status.name.toUpperCase(),
                      color: _statusColor(appt.status),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(
                      label: 'Token ${appt.tokenNumber}',
                      color: AppTheme.secondary,
                    ),
                    const Spacer(),
                    Text(
                      appt.bookingChannel,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppTheme.mutedText),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  appt.doctorName,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text('${appt.department} • ${appt.hospitalName}'),
                const SizedBox(height: 6),
                Text(
                  '${DateFormat('EEE, dd MMM yyyy').format(appt.dateTime)} at ${appt.slotLabel}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (onCancel != null &&
                    appt.status != AppointmentStatus.cancelled) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () => onShowQr(appt),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                        label: const Text('QR Pass'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => onReschedule?.call(appt.id),
                        child: const Text('Reschedule'),
                      ),
                      TextButton(
                        onPressed: () => onCancel?.call(appt.id),
                        style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
