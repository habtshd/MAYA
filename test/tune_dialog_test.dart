import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/core/tenant/presentation/screens/tenant_management_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Clicking tune icon opens Configure dialog cleanly', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: TenantManagementScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find the tune button
    final tuneBtn = find.byIcon(Icons.tune).first;
    expect(tuneBtn, findsOneWidget);

    // Tap it
    await tester.tap(tuneBtn);
    await tester.pumpAndSettle();

    // Verify dialog opened
    expect(find.text('Configure Maya International School'), findsOneWidget);
    expect(find.text('Logo & Info'), findsOneWidget);
    expect(find.text('Colors'), findsOneWidget);
    expect(find.text('Sidebar & Header'), findsOneWidget);
    expect(find.text('The Portals'), findsOneWidget);

    // Tap Save Changes
    final saveBtn = find.text('Save Changes');
    expect(saveBtn, findsOneWidget);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Dialog should close
    expect(find.text('Configure Maya International School'), findsNothing);
  });
}
