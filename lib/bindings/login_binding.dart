import 'package:get/get.dart';

import '../controllers/login_controller.dart';
import '../repositories/student_repository.dart';
import '../services/attendance_service.dart';

/// Binding encargado de garantizar e inyectar las dependencias base
/// ([StudentRepository] y [AttendanceService]) sin duplicar instancias,
/// además de registrar [LoginController] para el inicio de sesión y perfil.
class LoginBinding extends Bindings {
  final StudentRepository? customRepository;
  final AttendanceService? customService;

  LoginBinding({
    this.customRepository,
    this.customService,
  });

  /// Garantiza que el repositorio y servicio compartidos estén disponibles en GetX.
  static AttendanceService ensureCoreDependencies({
    StudentRepository? repository,
    AttendanceService? service,
  }) {
    final resolvedRepo = Get.isRegistered<StudentRepository>()
        ? Get.find<StudentRepository>()
        : Get.put<StudentRepository>(
            repository ?? InMemoryStudentRepository(),
            permanent: true,
          );

    final resolvedService = Get.isRegistered<AttendanceService>()
        ? Get.find<AttendanceService>()
        : Get.put<AttendanceService>(
            service ?? AttendanceService(repository: resolvedRepo),
            permanent: true,
          );

    return resolvedService;
  }

  @override
  void dependencies() {
    final service = ensureCoreDependencies(
      repository: customRepository,
      service: customService,
    );

    if (!Get.isRegistered<LoginController>()) {
      Get.put<LoginController>(
        LoginController(service: service),
        permanent: true,
      );
    }
  }
}
