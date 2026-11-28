import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/doctor_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/status_badge.dart';

class AdminOperationsScreen extends StatelessWidget {
  const AdminOperationsScreen({super.key});

  Future<void> _showEditHospitalDialog(BuildContext context) async {
    final hosp = context.read<HospitalProvider>().selectedHospital;
    final nameCtrl = TextEditingController(text: hosp.name);
    final logoCtrl = TextEditingController(text: hosp.logoLabel);
    final phoneCtrl = TextEditingController(text: hosp.phone);
    final addressCtrl = TextEditingController(text: hosp.address);
    final hoursCtrl =
        TextEditingController(text: '${hosp.openingHours} - ${hosp.closingHours}');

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
                decoration: const InputDecoration(labelText: 'Opening - Closing'),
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
                      closingHours:
                          parts.length > 1 ? parts.last.trim() : hosp.closingHours,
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
        text: existing != null ? existing.consultationFee.toInt().toString() : '700');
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
              final fee = double.tryParse(feeCtrl.text) ?? 600;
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

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final hospital = context.watch<HospitalProvider>().selectedHospital;

    return Scaffold(
      appBar: AppBar(title: const Text('Hospital Operations')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: admin.portalAccentColor.withValues(alpha: 0.14),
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
                      label: Text(d.name),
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
                'Doctors (${admin.doctors.length})',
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
          ...admin.doctors.map(
            (doc) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () => _showDoctorDialog(context, existing: doc),
                title: Text(
                  doc.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration:
                        doc.isActive ? null : TextDecoration.lineThrough,
                  ),
                ),
                subtitle: Text(
                  '${doc.department} • ₹${doc.consultationFee.toInt()} • ${doc.workingHoursLabel}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusBadge(
                      label: doc.isActive ? 'ACTIVE' : 'INACTIVE',
                      color: doc.isActive ? AppTheme.success : AppTheme.error,
                    ),
                    Switch(
                      value: doc.isActive,
                      onChanged: (val) =>
                          admin.toggleDoctorActive(doc.id, val),
                    ),
                  ],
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
