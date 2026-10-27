import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:maya_flutter/core/routing/app_router.dart';
import 'package:maya_flutter/core/theme/theme_provider.dart';
import 'package:maya_flutter/core/tenant/providers/tenant_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Try loading env vars. Since it might fail in tests or if file doesn't exist, wrap in try/catch.
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    // Ignore if not present
  }
  
  runApp(
    const ProviderScope(
      child: MayaApp(),
    ),
  );
}

class MayaApp extends ConsumerWidget {
  const MayaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeProvider);
    final tenant = ref.watch(tenantProvider);
    final lightTheme = ref.watch(dynamicLightTheme);
    final darkTheme = ref.watch(dynamicDarkTheme);

    return MaterialApp.router(
      title: tenant.name,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
