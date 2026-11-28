import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Health Hub')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                child: Text(
                  auth.userName.substring(0, 1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              title: Text(
                auth.userName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${auth.phone}\n${auth.email}'),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark Mode'),
              value: themeProv.isDark,
              onChanged: (_) => themeProv.toggleTheme(),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.hub_outlined, color: AppTheme.secondary),
              title: const Text('AI Command Center (Admin Preview)'),
              subtitle: const Text('Monitor agents, escalations & automation'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/admin/ai-center'),
            ),
          ),
          const SizedBox(height: 12),
          _MenuCard(
            items: [
              (
                icon: Icons.family_restroom_outlined,
                title: 'Family Members',
                subtitle: 'Manage dependents (Phase 4 API)'
              ),
              (
                icon: Icons.description_outlined,
                title: 'Digital Prescriptions',
                subtitle: 'Doctor-approved Rx & PDFs (Phase 8)'
              ),
              (
                icon: Icons.science_outlined,
                title: 'Laboratory Reports & Records',
                subtitle: 'Authorized patient records (Phase 4/8)'
              ),
              (
                icon: Icons.receipt_long_outlined,
                title: 'Payments & Receipts',
                subtitle: 'Razorpay & offline receipts (Phase 8)'
              ),
              (
                icon: Icons.support_agent_outlined,
                title: 'Help & Human Receptionist',
                subtitle: 'Escalate or submit feedback'
              ),
            ],
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () {
              auth.logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
            label: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<({IconData icon, String title, String subtitle})> items;

  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: items
            .map(
              (item) => ListTile(
                leading: Icon(item.icon, color: AppTheme.primary),
                title: Text(item.title),
                subtitle: Text(
                  item.subtitle,
                  style: const TextStyle(fontSize: 12, color: AppTheme.mutedText),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.title} — ${item.subtitle}')),
                  );
                },
              ),
            )
            .toList(),
      ),
    );
  }
}
