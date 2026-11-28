import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'providers/admin_provider.dart';
import 'providers/ai_chat_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/hospital_provider.dart';
import 'providers/theme_provider.dart';
import 'services/admin_api_service.dart';
import 'services/ai_chat_api_service.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/booking_api_service.dart';
import 'services/hospital_api_service.dart';

void main() {
  final apiClient = ApiClient();
  final authService = AuthService(apiClient);
  final hospitalApiService = HospitalApiService(apiClient);
  final bookingApiService = BookingApiService(apiClient);
  final adminApiService = AdminApiService(apiClient);

  runApp(
    MediConnectApp(
      authService: authService,
      hospitalApiService: hospitalApiService,
      bookingApiService: bookingApiService,
      adminApiService: adminApiService,
    ),
  );
}

class MediConnectApp extends StatelessWidget {
  final AuthService? authService;
  final HospitalApiService? hospitalApiService;
  final BookingApiService? bookingApiService;
  final AdminApiService? adminApiService;

  const MediConnectApp({
    super.key,
    this.authService,
    this.hospitalApiService,
    this.bookingApiService,
    this.adminApiService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
            create: (_) => AuthProvider(authService: authService)),
        ChangeNotifierProvider(
          create: (_) =>
              HospitalProvider(api: hospitalApiService)..initDemoState(),
        ),
        ChangeNotifierProvider(
            create: (_) => BookingProvider(api: bookingApiService)),
        ChangeNotifierProxyProvider<HospitalProvider, AiChatProvider>(
          create: (_) => AiChatProvider(api: AiChatApiService()),
          update: (_, hospital, aiChat) {
            final chat = aiChat ?? AiChatProvider(api: AiChatApiService());
            chat.attachHospitalProvider(hospital);
            return chat;
          },
        ),
        ChangeNotifierProxyProvider<HospitalProvider, AdminProvider>(
          create: (_) => AdminProvider(api: adminApiService),
          update: (_, hospital, admin) {
            final prov = admin ?? AdminProvider(api: adminApiService);
            prov.attachHospitalProvider(hospital);
            return prov;
          },
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProv, _) {
          return MaterialApp.router(
            title: 'MediConnect AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeProv.themeMode,
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
