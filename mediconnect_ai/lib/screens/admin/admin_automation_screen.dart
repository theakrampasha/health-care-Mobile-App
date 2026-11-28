import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import '../../widgets/status_badge.dart';

class AdminAutomationScreen extends StatelessWidget {
  const AdminAutomationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('AI & Automation Engine')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (admin.statusMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(admin.statusMessage!),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            'Automation Rules',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: admin.automationRules.map((rule) {
                return SwitchListTile(
                  title: Text(rule.name),
                  subtitle: Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${rule.triggerEvent} • ${rule.responsibleAgent}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusBadge(
                        label: rule.isLivePersisted ? 'LIVE DB' : 'DEMO',
                        color: rule.isLivePersisted
                            ? AppTheme.success
                            : AppTheme.warning,
                      ),
                    ],
                  ),
                  value: rule.enabled,
                  onChanged: (val) =>
                      admin.toggleAutomationRule(rule.id, val),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'AI Agent Controls (Local Demo)',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: admin.localAgentToggles.entries.map((entry) {
                return SwitchListTile(
                  title: Text(entry.key),
                  subtitle: StatusBadge(
                    label: entry.value ? 'ONLINE (DEMO)' : 'PAUSED (DEMO)',
                    color: entry.value ? AppTheme.success : AppTheme.warning,
                  ),
                  value: entry.value,
                  onChanged: (val) => admin.toggleLocalAgent(entry.key, val),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
