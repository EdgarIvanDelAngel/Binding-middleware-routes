import 'package:get/get.dart';

import '../models/attendance_summary.dart';
import '../models/student.dart';
import '../services/attendance_service.dart';

/// Controlador flaco con GetX para la gestión del estado de presentación de asistencia.
///
/// Utiliza `GetxController`, `GetBuilder` y `update()` para administrar:
/// - Lista general y filtrada de estudiantes (búsqueda y filtros de asistencia).
/// - Resumen e indicadores para el Dashboard.
/// - Registro individual y grupal de asistencia.
/// - Sincronización entre Dashboard, Lista, Registro Grupal y Detalle.
/// - Estados de carga y error.
class AttendanceController extends GetxController {
  final AttendanceService _service;

  List<Student> _students = <Student>[];
  String _searchQuery = '';
  AttendanceFilter _selectedFilter = AttendanceFilter.all;
  String? _selectedStudentId;

  bool _isLoading = false;
  bool _hasError = false;
  String _errorTitle = 'Ocurrió un error al cargar la lista';
  String _errorMessage = 'No se pudo conectar con el servidor escolar.';

  AttendanceController({required AttendanceService service})
      : _service = service {
    _students = _service.getCachedStudents();
  }

  /// Lista completa de estudiantes en el repositorio.
  List<Student> get students => _students;

  /// Lista de estudiantes filtrada por búsqueda y estado sin alterar el repositorio.
  List<Student> get filteredStudents => _service.filterStudents(
        query: _searchQuery,
        filter: _selectedFilter,
      );

  /// Resumen estadístico en tiempo real para el Dashboard.
  AttendanceSummary get summary => _service.getAttendanceSummary();

  String get searchQuery => _searchQuery;
  AttendanceFilter get selectedFilter => _selectedFilter;
  String? get selectedStudentId => _selectedStudentId;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String get errorTitle => _errorTitle;
  String get errorMessage => _errorMessage;

  /// Cuenta cuántos resultados coinciden con la búsqueda y filtro activos.
  int get filteredCount => filteredStudents.length;

  /// Indica si hay algún criterio de búsqueda o filtro activo.
  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _selectedFilter != AttendanceFilter.all;

  /// Selecciona el identificador del estudiante activo para la vista de detalle.
  void selectStudent(String studentId) {
    _selectedStudentId = studentId;
    update();
  }

  /// Actualiza el texto de búsqueda por nombre o identificador.
  void setSearchQuery(String query) {
    _searchQuery = query;
    update();
  }

  /// Actualiza el filtro de estado de asistencia (Todos, Presentes, Ausentes).
  void setAttendanceFilter(AttendanceFilter filter) {
    _selectedFilter = filter;
    update();
  }

  /// Limpia tanto el texto de búsqueda como el filtro de asistencia activo.
  void clearFilters() {
    _searchQuery = '';
    _selectedFilter = AttendanceFilter.all;
    update();
  }

  /// Solicita al servicio la consulta o recarga de estudiantes.
  Future<void> fetchStudents({bool forceError = false}) async {
    _isLoading = true;
    _hasError = false;
    update();

    try {
      _students = await _service.fetchStudents(forceError: forceError);
      _isLoading = false;
      _hasError = false;
      update();
    } on AttendanceServiceException catch (error) {
      _isLoading = false;
      _hasError = true;
      _errorTitle = error.title;
      _errorMessage = error.message;
      update();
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
    update();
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
    update();
  }

  /// Registra grupalmente a todos los estudiantes como presentes o ausentes.
  void markAllStudents({required bool isPresent}) {
    _service.registerBulkAttendance(isPresent: isPresent);
    _students = _service.getCachedStudents();
    update();
  }
}
