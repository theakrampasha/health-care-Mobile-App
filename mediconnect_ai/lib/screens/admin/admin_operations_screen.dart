import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/status_badge.dart';

class AdminOperationsScreen extends StatelessWidget {
  const AdminOperationsScreen({super.key});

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
            onPressed: () {
              context
                  .read<AdminProvider>()
                  .addLocalDemoDepartment(controller.text);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Added locally (Demo Mode — no backend write API exists).'),
                ),
              );
            },
            child: const Text('Add Locally'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddDoctorDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final deptCtrl = TextEditingController(text: 'Cardiology');
    final qualCtrl = TextEditingController(text: 'MBBS, MD');
    final feeCtrl = TextEditingController(text: '700');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Doctor (Local Demo)'),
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
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<AdminProvider>().addLocalDemoDoctor(
                    name: nameCtrl.text,
                    department: deptCtrl.text,
                    qualification: qualCtrl.text,
                    fee: double.tryParse(feeCtrl.text) ?? 600,
                  );
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Doctor added locally (Demo Mode — not saved to server).'),
                ),
              );
            },
            child: const Text('Add Locally'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Hospital Operations')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                .map((d) => Chip(label: Text(d.name)))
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
                onPressed: () => _showAddDoctorDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add (Demo)'),
              ),
            ],
          ),
          ...admin.doctors.map(
            (doc) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(doc.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${doc.department} • ${doc.qualification}'),
                trailing: StatusBadge(
                  label: '₹${doc.consultationFee.toInt()}',
                  color: admin.portalAccentColor,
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
