import 'package:get/get.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/login_controller.dart';
import 'login_binding.dart';

/// Binding para el panel principal (Dashboard).
///
/// Garantiza que los servicios base, [LoginController] y [AttendanceController]
/// estén disponibles y sincronizados antes de construir el Dashboard.
class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    final service = LoginBinding.ensureCoreDependencies();

    if (!Get.isRegistered<LoginController>()) {
      Get.put<LoginController>(
        LoginController(service: service),
        permanent: true,
      );
    }

    if (!Get.isRegistered<AttendanceController>()) {
      Get.put<AttendanceController>(
        AttendanceController(service: service),
        permanent: true,
      );
    }
  }
}
