import 'package:material_ui/material_ui.dart';
import '../config/api_config.dart';

class ServerConfigButton extends StatelessWidget {
  const ServerConfigButton({super.key});

  void _openDialog(BuildContext context) {
    final controller = TextEditingController(text: ApiConfig.currentHost);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server Host'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '• Emulator: 10.0.2.2\n• USB (adb reverse): 127.0.0.1\n• Same Wi-Fi: PC IPv4 (e.g. 192.168.42.92)',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Server Host / IP',
                hintText: '192.168.42.92',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ApiConfig.setServerHost('127.0.0.1');
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Server set to 127.0.0.1 (USB)')),
              );
            },
            child: const Text('USB (127.0.0.1)'),
          ),
          FilledButton(
            onPressed: () {
              ApiConfig.setServerHost(controller.text);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('Server host updated: ${ApiConfig.baseUrl}')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _openDialog(context),
      icon: const Icon(Icons.settings_ethernet_rounded, size: 18),
      label: Text('Server: ${ApiConfig.currentHost}'),
    );
  }
}
