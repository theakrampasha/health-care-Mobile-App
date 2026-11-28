import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediconnect_ai/main.dart';
import 'package:mediconnect_ai/providers/admin_provider.dart';
import 'package:mediconnect_ai/providers/ai_chat_provider.dart';
import 'package:mediconnect_ai/providers/auth_provider.dart';
import 'package:mediconnect_ai/providers/hospital_provider.dart';
import 'package:mediconnect_ai/services/demo_persistence_service.dart';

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

  test(
      'End-to-end Admin-to-Patient sync: add, edit, fee, remove, restore, branding & restart',
      () async {
    final persistence = DemoPersistenceService();
    final authProv = AuthProvider();
    final hospitalProv = HospitalProvider(demoStore: persistence);
    final adminProv = AdminProvider()..attachHospitalProvider(hospitalProv);
    final aiChatProv = AiChatProvider()..attachHospitalProvider(hospitalProv);

    // Admin logs in and adds Dr. Arjun Kumar (Cardiology, ₹500)
    authProv.loginDemo(
        identifier: 'admin@mediconnect.demo', role: UserRole.hospitalAdmin);
    await adminProv.addLocalDemoDoctor(
      name: 'Arjun Kumar',
      department: 'Cardiology',
      qualification: 'MBBS, DM (Cardiology)',
      fee: 500,
    );

    // Logout & log in as patient
    await authProv.logout();
    authProv.loginDemo(identifier: '+919876543210', role: UserRole.patient);
    expect(
      hospitalProv.filteredDoctors.any((d) => d.name == 'Dr. Arjun Kumar'),
      isTrue,
    );

    // Test 2 & 3: Rename to Dr. Arjun Sharma & update fee ₹500 -> ₹800
    final arjun = hospitalProv.filteredDoctors
        .firstWhere((d) => d.name == 'Dr. Arjun Kumar');
    await adminProv.updateDoctor(
      arjun.copyWith(name: 'Dr. Arjun Sharma', consultationFee: 800),
    );
    final updated = hospitalProv.findDoctorById(arjun.id)!;
    expect(updated.name, 'Dr. Arjun Sharma');
    expect(updated.consultationFee, 800);

    // AI Chat reflects updated name & fee
    await aiChatProv.sendMessage('Book appointment with Dr. Arjun Sharma');
    expect(aiChatProv.messages.last.text, contains('Dr. Arjun Sharma'));
    expect(aiChatProv.messages.last.text, contains('800'));

    // Remove Doctor soft-deactivates, updates department count & blocks slots
    final cardioCountBefore = hospitalProv.departments
        .firstWhere((d) => d.name == 'Cardiology')
        .doctorCount;
    await adminProv.toggleDoctorActive(arjun.id, false);
    expect(
      hospitalProv.filteredDoctors.any((d) => d.id == arjun.id),
      isFalse,
    );
    expect(
      hospitalProv.departments
          .firstWhere((d) => d.name == 'Cardiology')
          .doctorCount,
      cardioCountBefore - 1,
    );
    final blockedSlots =
        await hospitalProv.fetchSlotsForDoctor(arjun.id, '2026-11-28');
    expect(blockedSlots, isEmpty);

    // Restore Doctor reactivates and restores department count
    await adminProv.toggleDoctorActive(arjun.id, true);
    expect(
      hospitalProv.filteredDoctors.any((d) => d.id == arjun.id),
      isTrue,
    );
    expect(
      hospitalProv.departments
          .firstWhere((d) => d.name == 'Cardiology')
          .doctorCount,
      cardioCountBefore,
    );

    // Hospital branding & restart persistence
    await adminProv.updatePortalCustomization(title: 'Apex Care Hospital');
    final restarted = HospitalProvider(demoStore: persistence);
    await restarted.initDemoState();
    expect(restarted.selectedHospital.name, 'Apex Care Hospital');
    expect(
      restarted.allDoctors.any((d) => d.name == 'Dr. Arjun Sharma'),
      isTrue,
    );
  });

  test(
      'Regression: Live-to-Demo switch + Dr. Sync Test add, update, restart & remove',
      () async {
    final persistence = DemoPersistenceService();
    final hospitalProv = HospitalProvider(demoStore: persistence);
    final adminProv = AdminProvider()..attachHospitalProvider(hospitalProv);

    // 1. Switch to Demo Mode (even after any prior session)
    await hospitalProv.switchToDemoMode();

    // 2. Admin adds Dr. Sync Test (Cardiology, ₹750)
    await adminProv.addLocalDemoDoctor(
      name: 'Sync Test',
      department: 'Cardiology',
      qualification: 'MBBS, DM (Cardiology)',
      fee: 750,
    );

    // 3. Patient logs in using Demo Mode -> sees Dr. Sync Test with ₹750
    await hospitalProv.switchToDemoMode();
    final added = hospitalProv.filteredDoctors
        .firstWhere((d) => d.name == 'Dr. Sync Test');
    expect(added.consultationFee, 750);
    expect(added.isActive, isTrue);

    // 4. Admin updates to Dr. Sync Updated, ₹900
    await adminProv.updateDoctor(
      added.copyWith(name: 'Dr. Sync Updated', consultationFee: 900),
    );
    await hospitalProv.switchToDemoMode();
    final edited = hospitalProv.filteredDoctors
        .firstWhere((d) => d.name == 'Dr. Sync Updated');
    expect(edited.consultationFee, 900);

    // 5. App restart preserves Dr. Sync Updated
    final restarted = HospitalProvider(demoStore: persistence);
    await restarted.initDemoState();
    expect(
      restarted.filteredDoctors
          .any((d) => d.name == 'Dr. Sync Updated' && d.consultationFee == 900),
      isTrue,
    );

    // 6. Admin removes Dr. Sync Updated -> disappears from active patient list
    await adminProv.toggleDoctorActive(edited.id, false);
    expect(
      hospitalProv.filteredDoctors.any((d) => d.id == edited.id),
      isFalse,
    );
  });
}
