import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:maya_flutter/core/tenant/presentation/screens/tenant_management_screen.dart';
import 'package:maya_flutter/core/presentation/app_shell.dart';
import 'package:maya_flutter/core/tenant/models/organization_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AppShell + TenantManagementScreen builds cleanly', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AppShell(
            child: TenantManagementScreen(),
          ),
        ),
      ),
    );

    // Pump frames
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('International School Management Platform'), findsOneWidget);
    expect(find.text('Maya International School'), findsWidgets);
    expect(find.text('Brightside International School'), findsWidgets);
  });

  testWidgets('TenantManagementScreen handles legacy / null-containing JSON without throwing', (tester) async {
    // Simulating old localStorage data that lacked newer boolean properties
    final legacyMap = <String, dynamic>{
      'id': 'org-legacy-test',
      'name': 'Legacy School',
      'branding': <String, dynamic>{
        'logo': 'assets/images/logo.png',
        'primaryColorHex': '#123456',
        // showAcademicYearFooter and showAiButtonInHeader MISSING
      },
      'features': <String, dynamic>{
        'library': true,
        // all other 30 features MISSING or null
        'hostel': null,
      },
    };

    final org = Organization.fromJson(legacyMap);
    expect(org.branding.showAcademicYearFooter, isTrue);
    expect(org.branding.showAiButtonInHeader, isTrue);
    expect(org.features.students, isTrue);
    expect(org.features.hostel, isTrue);
    expect(org.features.isEnabled('hostel'), isTrue);
    expect(org.features.isEnabled('unknown_module'), isTrue);
    expect(org.isActive, isTrue);
  });
}
