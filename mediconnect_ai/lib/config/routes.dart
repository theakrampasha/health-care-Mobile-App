import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/admin/admin_automation_screen.dart';
import '../screens/admin/admin_customization_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_operations_screen.dart';
import '../screens/admin/admin_shell.dart';
import '../screens/admin/ai_command_center_screen.dart';
import '../screens/ai_assistant/ai_chat_screen.dart';
import '../screens/ai_assistant/ai_voice_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/patient/bookings_screen.dart';
import '../screens/patient/doctor_detail_screen.dart';
import '../screens/patient/doctors_screen.dart';
import '../screens/patient/patient_home_screen.dart';
import '../screens/patient/patient_shell.dart';
import '../screens/patient/profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          PatientShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/patient/home',
              builder: (context, state) => const PatientHomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/patient/doctors',
              builder: (context, state) => const DoctorsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/patient/ai-chat',
              builder: (context, state) => const AiChatScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/patient/bookings',
              builder: (context, state) => const BookingsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/patient/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/patient/doctor/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return DoctorDetailScreen(doctorId: id);
      },
    ),
    GoRoute(
      path: '/patient/ai-voice',
      builder: (context, state) => const AiVoiceScreen(),
    ),
    GoRoute(
      path: '/admin/ai-center',
      redirect: (context, state) {
        final auth = context.read<AuthProvider>();
        if (!auth.isAuthenticated) return '/login';
        if (auth.role != UserRole.hospitalAdmin) return '/patient/home';
        return null;
      },
      builder: (context, state) => const AiCommandCenterScreen(),
    ),
    StatefulShellRoute.indexedStack(
      redirect: (context, state) {
        final auth = context.read<AuthProvider>();
        if (!auth.isAuthenticated) return '/login';
        if (auth.role != UserRole.hospitalAdmin) return '/patient/home';
        return null;
      },
      builder: (context, state, navigationShell) =>
          AdminShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/dashboard',
              builder: (context, state) => const AdminDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/operations',
              builder: (context, state) => const AdminOperationsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/ai-rules',
              builder: (context, state) => const AdminAutomationScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/admin/customize',
              builder: (context, state) => const AdminCustomizationScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
