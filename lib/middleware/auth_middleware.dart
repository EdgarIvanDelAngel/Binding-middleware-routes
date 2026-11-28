import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../bindings/login_binding.dart';
import '../routes/app_routes.dart';
import '../services/attendance_service.dart';

/// Middleware de protección de navegación para la sesión simulada.
///
/// Responsabilidades:
/// - Impedir que un usuario sin sesión acceda al Dashboard o rutas protegidas,
///   redirigiéndolo a [AppRoutes.login].
/// - Impedir que un usuario autenticado vuelva innecesariamente a [AppRoutes.login],
///   redirigiéndolo a [AppRoutes.dashboard].
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({super.priority = 1});

  bool _hasActiveSession() {
    if (Get.isRegistered<AttendanceService>()) {
      return Get.find<AttendanceService>().isAuthenticated;
    }
    final service = LoginBinding.ensureCoreDependencies();
    return service.isAuthenticated;
  }

  @override
  RouteSettings? redirect(String? route) {
    final isAuthenticated = _hasActiveSession();
    final isLoginRoute = route == AppRoutes.login;

    if (!isAuthenticated && !isLoginRoute) {
      return const RouteSettings(name: AppRoutes.login);
    }

    if (isAuthenticated && isLoginRoute) {
      return const RouteSettings(name: AppRoutes.dashboard);
    }

    return null;
  }
}
