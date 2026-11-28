import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../services/ai_chat_api_service.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/doctor_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/sync_status_chip.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final hospitalProv = context.watch<HospitalProvider>();
    final bookingProv = context.watch<BookingProvider>();
    final upcoming = bookingProv.upcomingAppointments;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${auth.userName.split(' ').first}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              hospitalProv.selectedHospital.name,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.mutedText),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('2 Demo Notifications: Token C-14 update & Reminder'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => hospitalProv.loadFromBackend(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            const DemoBanner(),
            const SizedBox(height: 8),
            SyncStatusChip(
              status: hospitalProv.syncStatus,
              lastUpdated: hospitalProv.lastUpdated,
              onRetry: () => hospitalProv.loadFromBackend(),
            ),
            const SizedBox(height: 14),

          // Hospital Selector
          DropdownButtonFormField<String>(
            key: ValueKey(
              '${hospitalProv.selectedHospital.id}-${hospitalProv.selectedHospital.name}',
            ),
            isExpanded: true,
            initialValue: hospitalProv.selectedHospital.id,
            decoration: const InputDecoration(
              labelText: 'Selected Hospital & Branch',
              prefixIcon: Icon(Icons.local_hospital_outlined),
            ),
            items: hospitalProv.hospitals
                .map((h) => DropdownMenuItem(
                      value: h.id,
                      child: Text(
                        '${h.name} (${h.branchName})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ))
                .toList(),
            onChanged: (id) {
              if (id == null) return;
              final h = hospitalProv.hospitals.firstWhere((e) => e.id == id);
              hospitalProv.selectHospital(h);
            },
          ),
          const SizedBox(height: 16),

          // AI Appointment Booking Hero Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Book with MediConnect AI',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Ask in English, Kannada, or Hindi to find doctors, check real-time slots, and book instantly.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.primary,
                        ),
                        onPressed: () => context.go('/patient/ai-chat'),
                        icon: const Icon(Icons.chat_bubble_outline, size: 18),
                        label: const Text('Talk to AI'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.push('/patient/ai-voice'),
                      icon: const Icon(Icons.mic_rounded, size: 18),
                      label: const Text('Voice'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Omnichannel Quick Actions (WhatsApp & AI Telephony)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openWhatsAppDialog(context, auth.phone),
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: const Text('WhatsApp AI'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openCallDialog(
                    context,
                    auth.phone,
                    hospitalProv.selectedHospital.phone,
                    int.tryParse(hospitalProv.selectedHospital.id) ?? 1,
                  ),
                  icon: const Icon(Icons.call_outlined, size: 18),
                  label: const Text('Call Hospital'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Live Token & Upcoming Appointment
          if (upcoming.isNotEmpty) ...[
            Text(
              'Upcoming & Live Token',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge(
                          label: 'Token ${upcoming.first.tokenNumber}',
                          color: AppTheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label:
                              '~${upcoming.first.estimatedWaitMinutes} min wait',
                          color: AppTheme.accent,
                        ),
                        const Spacer(),
                        Text(
                          upcoming.first.slotLabel,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      upcoming.first.doctorName,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${upcoming.first.department} • ${upcoming.first.hospitalName}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.mutedText),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Departments
          Text(
            'Departments',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All'),
                    selected: hospitalProv.selectedDepartment == 'All',
                    onSelected: (_) => hospitalProv.selectDepartment('All'),
                  ),
                ),
                ...hospitalProv.activeDepartments.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(d.name),
                      selected: hospitalProv.selectedDepartment == d.name,
                      onSelected: (_) {
                        hospitalProv.selectDepartment(d.name);
                        context.go('/patient/doctors');
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Available Doctors
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Doctors',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => context.go('/patient/doctors'),
                child: const Text('See All'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ...hospitalProv.filteredDoctors.take(3).map(
                (doc) => DoctorCard(
                  doctor: doc,
                  onTap: () => context.push('/patient/doctor/${doc.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openWhatsAppDialog(BuildContext context, String phone) async {
    final controller =
        TextEditingController(text: 'Book a cardiologist appointment');
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('WhatsApp Cloud API (Phase 7)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Send a message to the /webhooks/whatsapp agent endpoint:',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'WhatsApp Message'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                final res = await AiChatApiService().testWhatsAppWebhook(
                  phone: phone,
                  message: controller.text,
                );
                final results = (res['results'] as List?) ?? [];
                final first = results.isNotEmpty
                    ? results.first as Map<String, dynamic>
                    : <String, dynamic>{};
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'WhatsApp AI (${first['delivery_status'] ?? 'ok'}): ${first['reply'] ?? 'Processed'}',
                    ),
                  ),
                );
              } catch (_) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Python AI service (port 8000) is offline. Start uvicorn to test WhatsApp AI.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  Future<void> _openCallDialog(
    BuildContext context,
    String callerPhone,
    String hospitalPhone,
    int hospitalId,
  ) async {
    final controller =
        TextEditingController(text: 'Check doctor availability today');
    final messenger = ScaffoldMessenger.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('AI Telephone Desk (Phase 7)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hospital Phone: $hospitalPhone',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text(
              'Test the /webhooks/telephony AI voice desk:',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Spoken Request'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                final res = await AiChatApiService().testTelephonyTurn(
                  callerPhone: callerPhone,
                  hospitalId: hospitalId,
                  transcript: controller.text,
                );
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('AI Call Desk: ${res['reply'] ?? 'Connected'}'),
                  ),
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Hospital Phone: $hospitalPhone (Start Python AI service on port 8000 for AI call test)',
                    ),
                  ),
                );
              }
            },
            child: const Text('Test AI Call'),
          ),
        ],
      ),
    );
  }
}
