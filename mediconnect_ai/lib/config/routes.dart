import 'package:go_router/go_router.dart';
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
      builder: (context, state) => const AiCommandCenterScreen(),
    ),
  ],
);
