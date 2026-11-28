import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/doctor_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/status_badge.dart';

class AdminOperationsScreen extends StatefulWidget {
  const AdminOperationsScreen({super.key});

  @override
  State<AdminOperationsScreen> createState() => _AdminOperationsScreenState();
}

class _AdminOperationsScreenState extends State<AdminOperationsScreen> {
  bool _showInactiveDoctors = false;

  Future<void> _showEditHospitalDialog(BuildContext context) async {
    final hosp = context.read<HospitalProvider>().selectedHospital;
    final nameCtrl = TextEditingController(text: hosp.name);
    final logoCtrl = TextEditingController(text: hosp.logoLabel);
    final phoneCtrl = TextEditingController(text: hosp.phone);
    final addressCtrl = TextEditingController(text: hosp.address);
    final hoursCtrl = TextEditingController(
        text: '${hosp.openingHours} - ${hosp.closingHours}');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Hospital Info (Local Demo)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Hospital Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: logoCtrl,
                decoration: const InputDecoration(labelText: 'Logo Initials'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Contact Phone'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: hoursCtrl,
                decoration:
                    const InputDecoration(labelText: 'Opening - Closing'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final parts = hoursCtrl.text.split('-');
              await context.read<AdminProvider>().updateHospitalDetails(
                    hosp.copyWith(
                      name: nameCtrl.text.trim(),
                      logoLabel: logoCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(),
                      openingHours: parts.first.trim(),
                      closingHours: parts.length > 1
                          ? parts.last.trim()
                          : hosp.closingHours,
                    ),
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save Locally'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddDepartmentDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Department (Local Demo)'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Department Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await context
                  .read<AdminProvider>()
                  .addLocalDemoDepartment(controller.text);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Add Locally'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDoctorDialog(BuildContext context,
      {DoctorModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final deptCtrl =
        TextEditingController(text: existing?.department ?? 'Cardiology');
    final qualCtrl =
        TextEditingController(text: existing?.qualification ?? 'MBBS, MD');
    final feeCtrl = TextEditingController(
        text: existing != null
            ? existing.consultationFee.toInt().toString()
            : '500');
    final hoursCtrl = TextEditingController(
        text: existing?.workingHoursLabel ?? '09:00 AM - 06:00 PM');
    final slotsCtrl = TextEditingController(
        text: existing != null
            ? existing.availableSlots.join(', ')
            : '10:00 AM, 11:00 AM, 04:00 PM');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null
            ? 'Add Doctor (Local Demo)'
            : 'Edit Doctor (Local Demo)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Doctor Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: deptCtrl,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qualCtrl,
                decoration: const InputDecoration(labelText: 'Qualification'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: feeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Fee (INR)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: hoursCtrl,
                decoration: const InputDecoration(labelText: 'Working Hours'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: slotsCtrl,
                decoration: const InputDecoration(
                    labelText: 'Slots (comma-separated)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final slots = slotsCtrl.text
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              final fee = double.tryParse(feeCtrl.text) ?? 500;
              final admin = context.read<AdminProvider>();

              if (existing == null) {
                await admin.addLocalDemoDoctor(
                  name: nameCtrl.text,
                  department: deptCtrl.text.trim(),
                  qualification: qualCtrl.text.trim(),
                  fee: fee,
                  workingHours: hoursCtrl.text.trim(),
                  slots: slots,
                );
              } else {
                await admin.updateDoctor(existing.copyWith(
                  name: nameCtrl.text.trim(),
                  department: deptCtrl.text.trim(),
                  qualification: qualCtrl.text.trim(),
                  consultationFee: fee,
                  workingHoursLabel: hoursCtrl.text.trim(),
                  availableSlots: slots,
                ));
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save Locally'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAvailabilityDialog(
      BuildContext context, DoctorModel doctor) async {
    final hoursCtrl = TextEditingController(text: doctor.workingHoursLabel);
    final durationCtrl = TextEditingController(
        text: doctor.consultationDurationMinutes.toString());
    final breaksCtrl =
        TextEditingController(text: doctor.breakTimes.join(', '));
    final leavesCtrl =
        TextEditingController(text: doctor.leaveDates.join(', '));
    final blockedCtrl =
        TextEditingController(text: doctor.blockedSlots.join(', '));

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Manage Availability • ${doctor.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: hoursCtrl,
                decoration: const InputDecoration(labelText: 'Working Hours'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: durationCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Consultation Duration (mins)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: breaksCtrl,
                decoration: const InputDecoration(
                    labelText: 'Break Times (comma-separated)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: leavesCtrl,
                decoration: const InputDecoration(
                    labelText: 'Leave Dates (YYYY-MM-DD, comma-separated)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: blockedCtrl,
                decoration: const InputDecoration(
                    labelText: 'Blocked Slots (comma-separated)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await context.read<AdminProvider>().updateDoctor(
                    doctor.copyWith(
                      workingHoursLabel: hoursCtrl.text.trim(),
                      consultationDurationMinutes:
                          int.tryParse(durationCtrl.text) ?? 15,
                      breakTimes: breaksCtrl.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      leaveDates: leavesCtrl.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      blockedSlots: blockedCtrl.text
                          .split(',')
                          .map((s) => s.trim())
                          .where((s) => s.isNotEmpty)
                          .toList(),
                    ),
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save Availability'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemoveDoctor(
      BuildContext context, DoctorModel doctor) async {
    final isLive = context.read<AuthProvider>().isLiveBackend;
    final messenger = ScaffoldMessenger.of(context);

    if (isLive) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Live backend has no doctor delete/deactivate API. Removal is supported in Demo Mode only.',
          ),
        ),
      );
      return;
    }

    final upcomingForDoctor = context
        .read<BookingProvider>()
        .upcomingAppointments
        .where((a) => a.doctorId == doctor.id)
        .toList();

    if (upcomingForDoctor.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Upcoming Appointments Found'),
          content: Text(
            '${doctor.name} has ${upcomingForDoctor.length} upcoming confirmed appointment(s). Please resolve or reschedule those appointments before removing this doctor.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final displayName =
        doctor.name.startsWith('Dr.') ? doctor.name : 'Dr. ${doctor.name}';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Doctor?'),
        content: Text(
          'Are you sure you want to remove $displayName from the active doctor list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove Doctor'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AdminProvider>().toggleDoctorActive(doctor.id, false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Doctor removed successfully.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final hospital = context.watch<HospitalProvider>().selectedHospital;
    final displayedDoctors = admin.doctors
        .where((d) => _showInactiveDoctors ? !d.isActive : d.isActive)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Hospital Operations')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    admin.portalAccentColor.withValues(alpha: 0.14),
                child: Text(
                  hospital.logoLabel,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: admin.portalAccentColor),
                ),
              ),
              title: Text(hospital.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                '${hospital.phone} • ${hospital.openingHours} - ${hospital.closingHours}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showEditHospitalDialog(context),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Departments (${admin.departments.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: () => _showAddDepartmentDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add (Demo)'),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: admin.departments
                .map((d) => FilterChip(
                      label: Text('${d.name} (${d.doctorCount})'),
                      selected: d.isActive,
                      onSelected: (val) =>
                          admin.toggleDepartmentActive(d.id, val),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Doctor Management (${displayedDoctors.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: () => _showDoctorDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add (Demo)'),
              ),
            ],
          ),
          Row(
            children: [
              ChoiceChip(
                label: const Text('Active Doctors'),
                selected: !_showInactiveDoctors,
                onSelected: (_) => setState(() => _showInactiveDoctors = false),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Inactive / Removed'),
                selected: _showInactiveDoctors,
                onSelected: (_) => setState(() => _showInactiveDoctors = true),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (displayedDoctors.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                _showInactiveDoctors
                    ? 'No inactive doctors.'
                    : 'No active doctors.',
                style: const TextStyle(color: AppTheme.mutedText),
              ),
            )
          else
            ...displayedDoctors.map(
              (doc) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    doc.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${doc.department} • ₹${doc.consultationFee.toInt()} • ${doc.workingHoursLabel}',
                  ),
                  trailing: doc.isActive
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            StatusBadge(
                              label: '₹${doc.consultationFee.toInt()}',
                              color: admin.portalAccentColor,
                            ),
                            PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'edit') {
                                  _showDoctorDialog(context, existing: doc);
                                } else if (action == 'availability') {
                                  _showAvailabilityDialog(context, doc);
                                } else if (action == 'remove') {
                                  _confirmRemoveDoctor(context, doc);
                                }
                              },
                              itemBuilder: (ctx) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit_outlined, size: 18),
                                      SizedBox(width: 8),
                                      Text('Edit Doctor'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'availability',
                                  child: Row(
                                    children: [
                                      Icon(Icons.schedule_outlined, size: 18),
                                      SizedBox(width: 8),
                                      Text('Manage Availability'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline_rounded,
                                          size: 18, color: AppTheme.error),
                                      SizedBox(width: 8),
                                      Text('Remove Doctor',
                                          style:
                                              TextStyle(color: AppTheme.error)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      : TextButton.icon(
                          onPressed: () {
                            admin.toggleDoctorActive(doc.id, true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${doc.name} restored.'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.restore_rounded, size: 18),
                          label: const Text('Restore Doctor'),
                        ),
                ),
              ),
            ),
          if (admin.showKnowledgeModule) ...[
            const SizedBox(height: 16),
            Text(
              'Approved Knowledge Base',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...admin.knowledgeDocs.map(
              (doc) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.menu_book_outlined,
                      color: AppTheme.secondary),
                  title: Text(doc['title']?.toString() ?? 'Policy'),
                  subtitle: Text(doc['content']?.toString() ?? ''),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
