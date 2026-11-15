import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../data/auth/auth_service.dart';
import '../models/driver.dart';
import '../models/vehicle.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/documents/document_list_screen.dart';
import '../screens/drivers/driver_form_screen.dart';
import '../screens/drivers/driver_list_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/maintenance/maintenance_list_screen.dart';
import '../screens/vehicles/vehicle_details_screen.dart';
import '../screens/vehicles/vehicle_form_screen.dart';
import '../screens/vehicles/vehicle_list_screen.dart';
import '../widgets/app_shell.dart';

/// Centralized route definitions and page generator for Stark Group VMS.
class AppRouter {
  static const String homeRoute = '/';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String resetPasswordRoute = '/reset-password';
  static const String forgotPasswordRoute = '/forgot-password';
  static const String dashboardRoute = '/dashboard';
  static const String vehiclesRoute = '/vehicles';
  static const String vehicleNewRoute = '/vehicles/new';
  static const String vehicleEditRoute = '/vehicles/edit';
  static const String vehicleDetailsRoute = '/vehicles/details';
  static const String documentsRoute = '/documents';
  static const String maintenanceRoute = '/maintenance';
  static const String driversRoute = '/drivers';
  static const String driverNewRoute = '/drivers/new';
  static const String driverEditRoute = '/drivers/edit';

  static const Set<String> _publicRoutes = {
    homeRoute,
    loginRoute,
    registerRoute,
    resetPasswordRoute,
    forgotPasswordRoute,
  };

  static const Set<String> _protectedRoutes = {
    dashboardRoute,
    vehiclesRoute,
    vehicleNewRoute,
    vehicleEditRoute,
    vehicleDetailsRoute,
    documentsRoute,
    maintenanceRoute,
    driversRoute,
    driverNewRoute,
    driverEditRoute,
  };

  /// Chooses the route used when the app starts after a browser refresh.
  ///
  /// A restored authenticated session returns the operator to the requested
  /// protected page, or to their dashboard when the browser was at a public
  /// page. This keeps a valid user in the app instead of presenting login.
  static String resolveInitialRoute({
    required bool isAuthenticated,
    String? requestedRoute,
  }) {
    final route = _normalizeRoute(requestedRoute);

    if (isAuthenticated) {
      return _protectedRoutes.contains(route) ? route : dashboardRoute;
    }

    return _publicRoutes.contains(route) || _protectedRoutes.contains(route)
        ? route
        : homeRoute;
  }

  static bool isPublicRoute(String? routeName) => _publicRoutes.contains(routeName);

  static String _normalizeRoute(String? requestedRoute) {
    final rawRoute = requestedRoute?.trim() ?? '';
    if (rawRoute.isEmpty || rawRoute == '/') return homeRoute;

    final uri = Uri.tryParse(rawRoute);
    var route = uri != null && uri.fragment.isNotEmpty
        ? uri.fragment
        : (uri?.path ?? rawRoute);

    final queryStart = route.indexOf('?');
    if (queryStart >= 0) {
      route = route.substring(0, queryStart);
    }
    if (!route.startsWith('/')) {
      route = '/$route';
    }
    if (route.length > 1 && route.endsWith('/')) {
      route = route.substring(0, route.length - 1);
    }
    return route;
  }

  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Public routes accessible without authentication
    final isPublic = isPublicRoute(settings.name);

    // Route guard: require active in-memory session for all protected routes
    if (!isPublic && !AuthService.instance.isAuthenticated) {
      return MaterialPageRoute(
        settings: const RouteSettings(name: loginRoute),
        builder: (_) => const LoginScreen(),
      );
    }

    switch (settings.name) {
      case homeRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );

      case loginRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );

      case registerRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );

      case resetPasswordRoute:
      case forgotPasswordRoute:
        final initialEmail = settings.arguments is String ? settings.arguments as String : null;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ResetPasswordScreen(initialEmail: initialEmail),
        );

      case dashboardRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DashboardScreen(),
        );

      case vehiclesRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const VehicleListScreen(),
        );

      case vehicleNewRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const VehicleFormScreen(),
        );

      case vehicleDetailsRoute:
        final args = settings.arguments;
        final int id;
        int initialTab = 0;
        if (args is int) {
          id = args;
        } else if (args is Vehicle) {
          id = args.id;
        } else if (args is String) {
          id = int.tryParse(args) ?? 1;
        } else if (args is Map) {
          id = int.tryParse(args['id']?.toString() ?? '1') ?? 1;
          if (args['initialTab'] != null) {
            initialTab = int.tryParse(args['initialTab'].toString()) ?? 0;
          }
        } else {
          id = 1;
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => VehicleDetailsScreen(vehicleId: id, initialTab: initialTab),
        );

      case documentsRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DocumentListScreen(),
        );

      case maintenanceRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MaintenanceListScreen(),
        );

      case vehicleEditRoute:
        final args = settings.arguments;
        if (args is Vehicle) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => VehicleFormScreen(vehicleToEdit: args),
          );
        } else if (args is int) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => VehicleFormScreen(vehicleId: args),
          );
        } else if (args is Map && args['id'] != null) {
          final id = int.tryParse(args['id'].toString());
          if (id != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => VehicleFormScreen(vehicleId: id),
            );
          }
        } else if (args is String) {
          final id = int.tryParse(args);
          if (id != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => VehicleFormScreen(vehicleId: id),
            );
          }
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const _VehicleNotFoundScreen(),
        );

      case driversRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DriverListScreen(),
        );

      case driverNewRoute:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DriverFormScreen(),
        );

      case driverEditRoute:
        final args = settings.arguments;
        if (args is Driver) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => DriverFormScreen(driverToEdit: args),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DriverListScreen(),
        );

      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
    }
  }
}

/// Recovery screen when attempting to navigate to an edit route without a valid vehicle.
class _VehicleNotFoundScreen extends StatelessWidget {
  const _VehicleNotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Vehicle Not Found',
      showBackButton: true,
      onBack: () => Navigator.of(context).pushReplacementNamed(AppRouter.vehiclesRoute),
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.space32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppTheme.errorRed,
                  ),
                  const SizedBox(height: AppTheme.space16),
                  const Text(
                    'Vehicle Not Found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: AppTheme.space8),
                  const Text(
                    'The vehicle could not be loaded or may have been deleted.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: AppTheme.space24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed(AppRouter.vehiclesRoute);
                    },
                    child: const Text('Back to Vehicles'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
