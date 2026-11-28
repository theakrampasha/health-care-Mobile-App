import 'package:material_ui/material_ui.dart';
import '../../config/theme.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/status_badge.dart';

class AiCommandCenterScreen extends StatefulWidget {
  const AiCommandCenterScreen({super.key});

  @override
  State<AiCommandCenterScreen> createState() => _AiCommandCenterScreenState();
}

class _AiCommandCenterScreenState extends State<AiCommandCenterScreen> {
  final Map<String, bool> _agentStates = {
    'Supervisor Agent': true,
    'Doctor Availability Agent': true,
    'Appointment Agent': true,
    'WhatsApp Agent': true,
    'Voice Agent': true,
    'Waiting List Agent': true,
    'Notification Agent': true,
    'Human Escalation Agent': true,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Command Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: const [
              _StatCard(
                label: 'Active AI Agents',
                value: '15 / 15',
                color: AppTheme.success,
              ),
              _StatCard(
                label: 'Booking Success Rate',
                value: '94.2%',
                color: AppTheme.primary,
              ),
              _StatCard(
                label: 'Human Escalations',
                value: '3 Open',
                color: AppTheme.warning,
              ),
              _StatCard(
                label: 'Avg Response Time',
                value: '1.2s',
                color: AppTheme.accent,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Agent Controls',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: _agentStates.entries.map((entry) {
                return SwitchListTile(
                  title: Text(entry.key),
                  subtitle: StatusBadge(
                    label: entry.value ? 'ONLINE' : 'PAUSED',
                    color: entry.value ? AppTheme.success : AppTheme.warning,
                  ),
                  value: entry.value,
                  onChanged: (val) =>
                      setState(() => _agentStates[entry.key] = val),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
