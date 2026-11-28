import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediconnect_ai/main.dart';

void main() {
  testWidgets('MediConnectApp renders splash screen and transitions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MediConnectApp());
    expect(find.text('MediConnect AI'), findsOneWidget);
    expect(find.byIcon(Icons.local_hospital_rounded), findsOneWidget);

    // Advance past splash timer so no pending timers remain.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
  });
}
