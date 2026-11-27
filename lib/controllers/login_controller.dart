import 'package:flutter/foundation.dart';

import '../models/teacher_session.dart';
import '../services/attendance_service.dart';

/// Controlador flaco para la pantalla de inicio de sesión simulado.
///
/// Recibe acciones de la vista, delega la operación en [AttendanceService]
/// y expone el estado de presentación.
class LoginController extends ChangeNotifier {
  final AttendanceService _service;

  bool _isLoading = false;
  String? _errorMessage;
  TeacherSession? _session;

  LoginController({required AttendanceService service}) : _service = service;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  TeacherSession? get session => _session;

  /// Ejecuta el inicio de sesión simulado y devuelve `true` si fue exitoso.
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    _isLoading = true;
    notifyListeners();

    try {
      _session = await _service.signIn(email: email, password: password);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AttendanceServiceException catch (error) {
      _isLoading = false;
      _errorMessage = error.message;
      notifyListeners();
      return false;
    }
  }

  /// Limpia el mensaje de error activo en la presentación.
  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }
}
