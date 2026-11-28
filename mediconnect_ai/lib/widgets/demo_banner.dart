import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../core/constants/demo_data.dart';
import '../providers/auth_provider.dart';

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isLive = context.watch<AuthProvider>().isLiveBackend;
    final color = isLive ? AppTheme.success : AppTheme.warning;
    final text = isLive
        ? 'LIVE BACKEND CONNECTED — Spring Boot + MySQL'
        : DemoData.demoBannerText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            isLive ? Icons.cloud_done_outlined : Icons.info_outline,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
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
