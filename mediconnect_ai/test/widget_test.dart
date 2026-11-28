import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediconnect_ai/main.dart';
import 'package:mediconnect_ai/providers/admin_provider.dart';

void main() {
  testWidgets('MediConnectApp renders splash screen and transitions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MediConnectApp());
    expect(find.text('MediConnect AI'), findsOneWidget);
    expect(find.byIcon(Icons.local_hospital_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
  });

  test('AdminProvider supports portal customization and local demo rules',
      () async {
    final provider = AdminProvider();
    expect(provider.automationRules.length, 4);

    await provider.toggleAutomationRule(1, false);
    expect(provider.automationRules.first.enabled, isFalse);

    provider.updatePortalCustomization(
      title: 'Apex Care Hospital',
      showAnalytics: false,
    );
    expect(provider.customHospitalTitle, 'Apex Care Hospital');
    expect(provider.showAnalyticsCard, isFalse);

    provider.addLocalDemoDepartment('Oncology');
    expect(provider.departments.any((d) => d.name == 'Oncology'), isTrue);
  });
}
