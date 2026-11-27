import 'package:flutter/foundation.dart';

import '../models/student.dart';
import '../services/attendance_service.dart';

/// Controlador flaco para la gestión del estado de presentación de asistencia.
///
/// Solo recibe acciones de la interfaz, invoca a [AttendanceService],
/// mantiene el estado de vista (carga, error y lista actual) y notifica cambios.
class AttendanceController extends ChangeNotifier {
  final AttendanceService _service;

  List<Student> _students = <Student>[];
  bool _isLoading = false;
  bool _hasError = false;
  String _errorTitle = 'Ocurrió un error al cargar la lista';
  String _errorMessage = 'No se pudo conectar con el servidor escolar.';

  AttendanceController({required AttendanceService service})
      : _service = service {
    _students = _service.getCachedStudents();
  }

  List<Student> get students => _students;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorTitle => _errorTitle;
  String get errorMessage => _errorMessage;

  /// Solicita al servicio la consulta o recarga de estudiantes.
  Future<void> fetchStudents({bool forceError = false}) async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      _students = await _service.fetchStudents(forceError: forceError);
      _isLoading = false;
      _hasError = false;
      notifyListeners();
    } on AttendanceServiceException catch (error) {
      _isLoading = false;
      _hasError = true;
      _errorTitle = error.title;
      _errorMessage = error.message;
      notifyListeners();
    }
  }

  /// Obtiene el detalle actualizado de un estudiante a través del servicio.
  Student getStudentById(String studentId) {
    return _service.getStudentDetail(studentId);
  }

  /// Alterna la asistencia de un estudiante delegando en el servicio.
  void toggleAttendanceById(String studentId) {
    _service.toggleStudentAttendance(studentId);
    _students = _service.getCachedStudents();
    notifyListeners();
  }

  /// Alterna la asistencia según su posición en la lista actual.
  void toggleAttendanceAt(int index) {
    if (index < 0 || index >= _students.length) return;
    toggleAttendanceById(_students[index].id);
  }

  /// Establece explícitamente el estado de asistencia de un estudiante.
  void updateAttendance(String studentId, bool isPresent) {
    _service.registerAttendance(
      studentId: studentId,
      isPresent: isPresent,
    );
    _students = _service.getCachedStudents();
    notifyListeners();
  }
}
