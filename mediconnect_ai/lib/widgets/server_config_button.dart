import 'package:material_ui/material_ui.dart';
import '../config/api_config.dart';

class ServerConfigButton extends StatefulWidget {
  const ServerConfigButton({super.key});

  @override
  State<ServerConfigButton> createState() => _ServerConfigButtonState();
}

class _ServerConfigButtonState extends State<ServerConfigButton> {
  void _openDialog() {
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
              '• Same Wi-Fi: 192.168.42.92\n• Emulator: 10.0.2.2\n• USB (adb reverse): 127.0.0.1',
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
              ApiConfig.setServerHost('10.0.2.2');
              setState(() {});
              Navigator.of(ctx).pop();
            },
            child: const Text('Emulator'),
          ),
          TextButton(
            onPressed: () {
              ApiConfig.setServerHost('127.0.0.1');
              setState(() {});
              Navigator.of(ctx).pop();
            },
            child: const Text('USB'),
          ),
          FilledButton(
            onPressed: () {
              ApiConfig.setServerHost(controller.text);
              setState(() {});
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('Server updated: ${ApiConfig.baseUrl}')),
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
      onPressed: _openDialog,
      icon: const Icon(Icons.settings_ethernet_rounded, size: 18),
      label: Text('Server: ${ApiConfig.currentHost}'),
    );
  }
}
