import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediconnect_ai/main.dart';
import 'package:mediconnect_ai/providers/admin_provider.dart';
import 'package:mediconnect_ai/providers/ai_chat_provider.dart';
import 'package:mediconnect_ai/providers/auth_provider.dart';
import 'package:mediconnect_ai/providers/booking_provider.dart';
import 'package:mediconnect_ai/providers/hospital_provider.dart';
import 'package:mediconnect_ai/providers/theme_provider.dart';
import 'package:mediconnect_ai/screens/auth/login_screen.dart';
import 'package:mediconnect_ai/services/demo_persistence_service.dart';
import 'package:provider/provider.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('MediConnectApp renders splash screen and transitions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MediConnectApp());
    expect(find.text('MediConnect AI'), findsOneWidget);
    expect(find.byIcon(Icons.local_hospital_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('Test Case 6: LoginScreen removes demo buttons and shows Sign In',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => HospitalProvider()),
          ChangeNotifierProvider(create: (_) => BookingProvider()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );
    expect(find.text('Quick Demo Patient Login'), findsNothing);
    expect(find.text('Hospital Admin Portal (Demo)'), findsNothing);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  test('Test Cases 1-5 & 10-12: Unified Auth, Dev Admin, Registration & Restart',
      () async {
    final persistence = DemoPersistenceService();
    final auth = AuthProvider(demoStore: persistence);

    // TC1: Admin login with 9998887776 / 123456
    final adminOk = await auth.signIn(
      hospitalId: 1,
      phone: '9998887776',
      password: '123456',
    );
    expect(adminOk, AuthOutcome.successAdmin);
    expect(auth.role, UserRole.hospitalAdmin);
    await auth.logout();

    // TC2: Admin login with wrong password
    final adminBad = await auth.signIn(
      hospitalId: 1,
      phone: '9998887776',
      password: 'wrong',
    );
    expect(adminBad, AuthOutcome.invalidCredentials);
    expect(auth.isAuthenticated, isFalse);

    // TC5: Unregistered user
    final notFound = await auth.signIn(
      hospitalId: 1,
      phone: '9000000000',
      password: 'password123',
    );
    expect(notFound, AuthOutcome.notFound);
    expect(auth.errorMessage, 'Account not found. Please create an account.');

    // TC11: Reserved admin mobile number cannot be registered
    final reservedReg = await auth.registerAccount(
      hospitalId: 1,
      fullName: 'Fake Admin',
      phone: '9998887776',
      password: 'password123',
    );
    expect(reservedReg, isFalse);

    // TC3 & TC4: Register new patient -> always UserRole.patient -> logout -> login
    final regOk = await auth.registerAccount(
      hospitalId: 1,
      fullName: 'Aarav Patient',
      phone: '9876501234',
      email: 'aarav@example.com',
      password: 'secret123',
    );
    expect(regOk, isTrue);
    expect(auth.role, UserRole.patient);
    await auth.logout();

    // TC10: Simulated app restart -> registered patient can still log in
    final restartedAuth = AuthProvider(demoStore: persistence);
    final loginAfterRestart = await restartedAuth.signIn(
      hospitalId: 1,
      phone: '9876501234',
      password: 'secret123',
    );
    expect(loginAfterRestart, AuthOutcome.successPatient);
    expect(restartedAuth.role, UserRole.patient);
  });

  test(
      'Test Cases 7-9 & Dr. Sync Test regression: Admin-to-Patient & AI sync',
      () async {
    final persistence = DemoPersistenceService();
    final hospitalProv = HospitalProvider(demoStore: persistence);
    final adminProv = AdminProvider()..attachHospitalProvider(hospitalProv);
    final aiChatProv = AiChatProvider()..attachHospitalProvider(hospitalProv);

    await hospitalProv.switchToDemoMode();

    await adminProv.addLocalDemoDoctor(
      name: 'Sync Test',
      department: 'Cardiology',
      qualification: 'MBBS, DM (Cardiology)',
      fee: 750,
    );

    await hospitalProv.switchToDemoMode();
    final added = hospitalProv.filteredDoctors
        .firstWhere((d) => d.name == 'Dr. Sync Test');
    expect(added.consultationFee, 750);

    await adminProv.updateDoctor(
      added.copyWith(name: 'Dr. Sync Updated', consultationFee: 900),
    );
    await hospitalProv.switchToDemoMode();
    final edited = hospitalProv.filteredDoctors
        .firstWhere((d) => d.name == 'Dr. Sync Updated');
    expect(edited.consultationFee, 900);

    await aiChatProv.sendMessage('Book appointment with Dr. Sync Updated');
    expect(aiChatProv.messages.last.text, contains('Dr. Sync Updated'));
    expect(aiChatProv.messages.last.text, contains('900'));

    await adminProv.toggleDoctorActive(edited.id, false);
    expect(
      hospitalProv.filteredDoctors.any((d) => d.id == edited.id),
      isFalse,
    );
  });
}
