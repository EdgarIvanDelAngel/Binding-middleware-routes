import 'package:get/get.dart';

import '../models/teacher_session.dart';
import '../services/attendance_service.dart';

/// Controlador flaco con GetX para la gestión del inicio y cierre de sesión simulado.
///
/// Utiliza `GetxController` y `update()` (con `GetBuilder`) para notificar
/// estados de carga, error y sesión activa sin variables Rx ni Obx.
class LoginController extends GetxController {
  final AttendanceService _service;

  bool _isLoading = false;
  String? _errorMessage;

  LoginController({required AttendanceService service}) : _service = service;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  TeacherSession? get session => _service.currentSession;
  bool get isAuthenticated => _service.isAuthenticated;

  /// Ejecuta el inicio de sesión simulado y devuelve `true` si fue exitoso.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _isLoading = true;
    update();

    try {
      await _service.signIn(email: email, password: password);
      _isLoading = false;
      update();
      return true;
    } on AttendanceServiceException catch (error) {
      _isLoading = false;
      _errorMessage = error.message;
      update();
      return false;
    }
  }

  /// Cierra la sesión simulada actual y limpia el estado de autenticación.
  void logout() {
    _service.signOut();
    _errorMessage = null;
    _isLoading = false;
    update();
  }

  /// Limpia el mensaje de error activo en la presentación.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      update();
    }
  }
}
