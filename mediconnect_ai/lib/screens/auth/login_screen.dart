import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../widgets/demo_banner.dart';
import '../../widgets/server_config_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierController = TextEditingController(text: '+919876543210');
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLiveSignIn() async {
    final auth = context.read<AuthProvider>();
    final hospitalProv = context.read<HospitalProvider>();
    final bookingProv = context.read<BookingProvider>();

    final ok = await auth.loginLive(
      hospitalId: 1,
      phone: _identifierController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (ok) {
      await hospitalProv.loadFromBackend();
      if (auth.role == UserRole.hospitalAdmin) {
        if (mounted) context.go('/admin/dashboard');
        return;
      }
      await bookingProv.loadPatientAppointments(auth.patientId);
      if (mounted) context.go('/patient/home');
    }
  }

  Future<void> _handleDemoSignIn() async {
    final auth = context.read<AuthProvider>();
    final hospitalProv = context.read<HospitalProvider>();
    auth.loginDemo(
      identifier: _identifierController.text,
      role: UserRole.patient,
    );
    await hospitalProv.switchToDemoMode();
    if (mounted) context.go('/patient/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DemoBanner(),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.health_and_safety_rounded,
                  color: AppTheme.primary,
                  size: 36,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Welcome to MediConnect AI',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to the Spring Boot backend or preview in Demo Mode.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppTheme.mutedText),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _identifierController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixIcon: Icon(Icons.phone_android_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                ),
              ),
              if (auth.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  auth.errorMessage!,
                  style: const TextStyle(color: AppTheme.error, fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: auth.isLoading ? null : _handleLiveSignIn,
                child: auth.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Sign In (Live Backend)'),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _handleDemoSignIn,
                  child: const Text('Quick Demo Patient Login'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final auth = context.read<AuthProvider>();
                    final hospitalProv = context.read<HospitalProvider>();
                    auth.loginDemo(
                      identifier: 'admin@mediconnect.demo',
                      role: UserRole.hospitalAdmin,
                    );
                    await hospitalProv.switchToDemoMode();
                    if (context.mounted) context.go('/admin/dashboard');
                  },
                  icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                  label: const Text('Hospital Admin Portal (Demo)'),
                ),
              ],
              const SizedBox(height: 8),
              const Center(child: ServerConfigButton()),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('New patient?'),
                  TextButton(
                    onPressed: () => context.push('/register'),
                    child: const Text('Create Account'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
