import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/status_badge.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isLive = context.read<AuthProvider>().isLiveBackend;
      context.read<AdminProvider>().loadDashboard(isLiveAuthenticated: isLive);
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final auth = context.watch<AuthProvider>();
    final accent = admin.portalAccentColor;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              admin.customHospitalTitle,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const Text(
              'Hospital Administrator Portal',
              style: TextStyle(fontSize: 12, color: AppTheme.mutedText),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Live Metrics',
            onPressed: () =>
                admin.loadDashboard(isLiveAuthenticated: auth.isLiveBackend),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Exit to Login',
            onPressed: () {
              auth.logout();
              context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ModeBanner(isLive: admin.isLiveConnected),
          const SizedBox(height: 14),
          if (admin.isLoading) const LinearProgressIndicator(),
          if (admin.showAnalyticsCard) ...[
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.55,
              children: [
                _KpiCard(
                  label: 'Active AI Agents',
                  value: '${admin.activeAgents} / 15',
                  color: AppTheme.success,
                ),
                _KpiCard(
                  label: 'Automation Rules',
                  value: '${admin.totalRules}',
                  color: accent,
                ),
                _KpiCard(
                  label: 'Rule Executions',
                  value: '${admin.totalExecutions}',
                  color: AppTheme.secondary,
                ),
                _KpiCard(
                  label: 'Total Appointments',
                  value: '${admin.totalAppointments}',
                  color: AppTheme.accent,
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (admin.showSubscriptionCard) ...[
            Card(
              child: ListTile(
                leading: Icon(Icons.workspace_premium_rounded, color: accent),
                title: Text(
                  'Plan: ${admin.subscriptionPlan}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('AI Monthly Quota: ${admin.aiQuota} requests'),
                trailing: StatusBadge(
                  label: admin.subscriptionStatus,
                  color: AppTheme.success,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            'Quick Portal Actions',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.medical_services_outlined, color: accent),
                  title: const Text('Doctors, Departments & Knowledge'),
                  subtitle: Text(
                    '${admin.doctors.length} doctors • ${admin.departments.length} departments',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/admin/operations'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.bolt_rounded, color: accent),
                  title: const Text('Automation Rules & AI Controls'),
                  subtitle: const Text('Toggle live hospital rules & view logs'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/admin/ai-rules'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.palette_outlined, color: accent),
                  title: const Text('Customize Hospital Portal'),
                  subtitle: const Text('Branding, accent color & module visibility'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go('/admin/customize'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeBanner extends StatelessWidget {
  final bool isLive;

  const _ModeBanner({required this.isLive});

  @override
  Widget build(BuildContext context) {
    final color = isLive ? AppTheme.success : AppTheme.warning;
    final msg = isLive
        ? 'LIVE SERVER SYNC — Analytics & Automation toggles connected to Spring Boot.'
        : 'LOCAL DEMO MODE — Unsupported write actions previewed locally (not saved to server).';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(isLive ? Icons.cloud_done_outlined : Icons.info_outline,
              size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              msg,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiCard({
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
