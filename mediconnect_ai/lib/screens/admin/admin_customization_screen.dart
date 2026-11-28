import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';

class AdminCustomizationScreen extends StatefulWidget {
  const AdminCustomizationScreen({super.key});

  @override
  State<AdminCustomizationScreen> createState() =>
      _AdminCustomizationScreenState();
}

class _AdminCustomizationScreenState extends State<AdminCustomizationScreen> {
  late final TextEditingController _titleController;

  final List<({String name, Color color})> _palette = const [
    (name: 'Royal Blue', color: AppTheme.primary),
    (name: 'Medical Teal', color: AppTheme.secondary),
    (name: 'Cyan', color: AppTheme.accent),
    (name: 'Emerald', color: AppTheme.success),
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: context.read<AdminProvider>().customHospitalTitle,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Customize Admin Portal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.warning.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'LOCAL CUSTOMIZATION — Portal branding and module toggles apply locally on this device (no backend branding API).',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Hospital Portal Display Name',
              prefixIcon: Icon(Icons.local_hospital_outlined),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () {
              admin.updatePortalCustomization(title: _titleController.text);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Portal title updated locally.')),
              );
            },
            child: const Text('Save Display Name'),
          ),
          const SizedBox(height: 20),
          Text(
            'Portal Accent Color',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _palette.map((item) {
              final selected = admin.portalAccentColor == item.color;
              return ChoiceChip(
                label: Text(item.name),
                selected: selected,
                selectedColor: item.color.withValues(alpha: 0.2),
                onSelected: (_) =>
                    admin.updatePortalCustomization(accentColor: item.color),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Enabled Portal Modules',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Analytics KPI Grid'),
                  value: admin.showAnalyticsCard,
                  onChanged: (v) =>
                      admin.updatePortalCustomization(showAnalytics: v),
                ),
                SwitchListTile(
                  title: const Text('Subscription Plan Card'),
                  value: admin.showSubscriptionCard,
                  onChanged: (v) =>
                      admin.updatePortalCustomization(showSubscription: v),
                ),
                SwitchListTile(
                  title: const Text('Knowledge Base Module'),
                  value: admin.showKnowledgeModule,
                  onChanged: (v) =>
                      admin.updatePortalCustomization(showKnowledge: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Reset Demo Data?'),
                  content: const Text(
                    'This will restore all hospital branding, doctors, departments, and rules to their default demonstration values.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                await admin.resetLocalDemoData();
                _titleController.text = admin.customHospitalTitle;
              }
            },
            icon: const Icon(Icons.restore_rounded),
            label: const Text('Reset Local Demo & Customizations'),
          ),
        ],
      ),
    );
  }
}
