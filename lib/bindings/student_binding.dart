import 'package:get/get.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/login_controller.dart';
import 'login_binding.dart';

/// Binding para las pantallas de listado, detalle y registro grupal de estudiantes.
///
/// Garantiza la disponibilidad de [AttendanceController] y [LoginController]
/// sin crear instancias duplicadas.
class StudentBinding extends Bindings {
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
