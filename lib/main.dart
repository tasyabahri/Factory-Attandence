import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/themes/app_theme.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/attendance_screen.dart';
import 'presentation/screens/face_capture_screen.dart';
import 'presentation/screens/admin_screen.dart';

/// Application entry point.
///
/// Initializes Firebase, seeds dummy employees for testing, and starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with auto-generated options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await initializeDateFormatting('id_ID', null);

  // Seed dummy employee accounts for local/demo environment
  try {
    final authRepo = AuthRepositoryImpl();
    await authRepo.seedDummyEmployees();
  } catch (e) {
    debugPrint('Failed to seed dummy employees: $e');
  }

  runApp(
    // ProviderScope is the root Riverpod container
    const ProviderScope(child: FactoryAttendanceApp()),
  );
}

/// Root widget of the Factory Attendance application.
class FactoryAttendanceApp extends StatelessWidget {
  const FactoryAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Factory Attendance',
      debugShowCheckedModeBanner: false,

      // ── Theme ─────────────────────────────────────────────────────────────
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      // ── Routing ───────────────────────────────────────────────────────────
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        DashboardScreen.routeName: (ctx) {
          final employeeId =
              ModalRoute.of(ctx)!.settings.arguments as String? ?? '';
          return DashboardScreen(employeeId: employeeId);
        },
        AttendanceScreen.routeName: (ctx) {
          final employeeId =
              ModalRoute.of(ctx)!.settings.arguments as String? ?? '';
          return AttendanceScreen(employeeId: employeeId);
        },
        FaceCaptureScreen.routeName: (_) => const FaceCaptureScreen(),
        AdminScreen.routeName: (_) => const AdminScreen(),
      },
    );
  }
}
