import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediconnect_ai/main.dart';
import 'package:mediconnect_ai/providers/admin_provider.dart';
import 'package:mediconnect_ai/providers/ai_chat_provider.dart';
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

  test('Admin changes sync to Patient Provider, AI Chat, and survive restart',
      () async {
    final persistence = DemoPersistenceService();
    final hospitalProv = HospitalProvider(demoStore: persistence);
    final adminProv = AdminProvider()..attachHospitalProvider(hospitalProv);
    final aiChatProv = AiChatProvider()..attachHospitalProvider(hospitalProv);

    // TC1 & TC3: Doctor name & consultation fee update
    final originalDoc = hospitalProv.allDoctors.first;
    await adminProv.updateDoctor(
      originalDoc.copyWith(name: 'Dr. Ramesh Kumar', consultationFee: 600),
    );
    expect(
      hospitalProv.filteredDoctors.first.name,
      'Dr. Ramesh Kumar',
    );
    expect(hospitalProv.filteredDoctors.first.consultationFee, 600);

    // TC12: AI Chat (Demo fallback) reflects updated doctor name & ₹600 fee
    await aiChatProv.sendMessage('Book appointment with Dr. Ramesh Kumar');
    expect(aiChatProv.messages.last.text, contains('Dr. Ramesh Kumar'));
    expect(aiChatProv.messages.last.text, contains('600'));

    // TC2: Add new doctor appears in Patient listing
    await adminProv.addLocalDemoDoctor(
      name: 'Neha Verma',
      department: 'Cardiology',
      qualification: 'MBBS, DM',
      fee: 950,
    );
    expect(
      hospitalProv.filteredDoctors.any((d) => d.name == 'Dr. Neha Verma'),
      isTrue,
    );

    // TC6: Deactivate doctor hides from Patient listing & blocks slots
    final neha = hospitalProv.filteredDoctors
        .firstWhere((d) => d.name == 'Dr. Neha Verma');
    await adminProv.toggleDoctorActive(neha.id, false);
    expect(
      hospitalProv.filteredDoctors.any((d) => d.id == neha.id),
      isFalse,
    );
    final slots = await hospitalProv.fetchSlotsForDoctor(neha.id, '2026-11-28');
    expect(slots, isEmpty);

    // TC7: Department creation reflects in activeDepartments
    await adminProv.addLocalDemoDepartment('Oncology');
    expect(
      hospitalProv.activeDepartments.any((d) => d.name == 'Oncology'),
      isTrue,
    );

    // TC8: Hospital branding update
    await adminProv.updatePortalCustomization(title: 'Apex Care Hospital');
    expect(hospitalProv.selectedHospital.name, 'Apex Care Hospital');

    // TC9: Simulated app restart restores persisted demo state
    final restartedHospital = HospitalProvider(demoStore: persistence);
    await restartedHospital.initDemoState();
    expect(restartedHospital.selectedHospital.name, 'Apex Care Hospital');
    expect(
      restartedHospital.allDoctors.any((d) => d.name == 'Dr. Ramesh Kumar'),
      isTrue,
    );
    expect(
      restartedHospital.departments.any((d) => d.name == 'Oncology'),
      isTrue,
    );

    // Reset Demo Data restores defaults
    await adminProv.resetLocalDemoData();
    expect(
      hospitalProv.selectedHospital.name,
      'MediConnect Super Specialty Hospital',
    );
  });
}
