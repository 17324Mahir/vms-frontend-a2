import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'data/auth/auth_service.dart';
import 'router/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Start background keep-alive heartbeat to wake up backend and keep it warm
  AuthService.instance.startKeepAlive();
  runApp(const StarkVmsApp());
}

/// Root application widget for Stark Group Vehicle Management System (VMS).
class StarkVmsApp extends StatelessWidget {
  /// An explicit route is useful for deep links and tests. When omitted, the
  /// app derives the route from the browser URL and the restored auth session.
  final String? initialRoute;

  const StarkVmsApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    final launchRoute = initialRoute ?? AppRouter.resolveInitialRoute(
      isAuthenticated: AuthService.instance.isAuthenticated,
      requestedRoute: WidgetsBinding.instance.platformDispatcher.defaultRouteName,
    );

    return MaterialApp(
      title: 'Stark Group - Vehicle Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: launchRoute,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}
