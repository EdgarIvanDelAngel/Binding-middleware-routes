import '../models/attendance_summary.dart';
import '../models/student.dart';
import '../models/teacher_session.dart';
import '../repositories/student_repository.dart';

/// Excepción centralizada para errores de operaciones de la capa de servicios.
class AttendanceServiceException implements Exception {
  final String title;
  final String message;

  const AttendanceServiceException({
    required this.title,
    required this.message,
  });

  @override
  String toString() => message;
}

/// Capa de servicio que coordina las operaciones de estudiantes,
/// registro de asistencia individual y grupal, filtrado, sesión simulada
/// y comunicación con repositorios.
class AttendanceService {
  final StudentRepository _repository;
  final Duration loginDelay;
  TeacherSession? _currentSession;

  AttendanceService({
    required StudentRepository repository,
    this.loginDelay = const Duration(seconds: 1),
  }) : _repository = repository;

  /// Sesión activa del docente, si existe.
  TeacherSession? get currentSession => _currentSession;

  /// Indica si existe una sesión simulada válida y activa.
  bool get isAuthenticated =>
      _currentSession != null && _currentSession!.isAuthenticated;

  /// Coordina el inicio de sesión simulado validando las reglas en el modelo de dominio.
  Future<TeacherSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final session = TeacherSession.authenticate(
        email: email,
        password: password,
      );

      if (loginDelay > Duration.zero) {
        await Future.delayed(loginDelay);
      }

      _currentSession = session;
      return session;
    } on FormatException catch (error) {
      throw AttendanceServiceException(
        title: 'Datos de acceso inválidos',
        message: error.message,
      );
    } catch (_) {
      throw const AttendanceServiceException(
        title: 'Error de autenticación',
        message: 'No fue posible iniciar sesión en este momento.',
      );
    }
  }

  /// Cierra la sesión simulada actual y limpia el estado de autenticación.
  void signOut() {
    _currentSession = null;
  }

  /// Obtiene la lista de estudiantes conservando los cambios guardados temporalmente.
  List<Student> getCachedStudents() {
    try {
      return _repository.getTemporaryChanges();
    } catch (_) {
      throw const AttendanceServiceException(
        title: 'Ocurrió un error al cargar la lista',
        message: 'No se pudo recuperar el estado temporal de asistencia.',
      );
    }
  }

  /// Consulta y sincroniza los estudiantes desde el repositorio.
  Future<List<Student>> fetchStudents({bool forceError = false}) async {
    try {
      return await _repository.getStudents(forceError: forceError);
    } on StateError catch (error) {
      throw AttendanceServiceException(
        title: 'Ocurrió un error al cargar la lista',
        message: error.message,
      );
    } catch (_) {
      throw const AttendanceServiceException(
        title: 'Ocurrió un error al cargar la lista',
        message: 'No se pudo conectar con el servidor escolar.',
      );
    }
  }

  /// Consulta el detalle de un estudiante por su identificador.
  Student getStudentDetail(String studentId) {
    final student = _repository.getStudentById(studentId);
    if (student == null) {
      throw AttendanceServiceException(
        title: 'Estudiante no encontrado',
        message: 'No existe un estudiante registrado con el ID #$studentId.',
      );
    }
    return student;
  }

  /// Coordina la actualización del estado de asistencia de un estudiante.
  Student registerAttendance({
    required String studentId,
    required bool isPresent,
  }) {
    try {
      return _repository.updateAttendance(studentId, isPresent);
    } on ArgumentError catch (error) {
      throw AttendanceServiceException(
        title: 'Error al registrar asistencia',
        message: error.message?.toString() ??
            'Identificador de estudiante inválido.',
      );
    } catch (_) {
      throw const AttendanceServiceException(
        title: 'Error al registrar asistencia',
        message: 'No se pudo guardar temporalmente el cambio de asistencia.',
      );
    }
  }

  /// Alterna el estado de asistencia de un estudiante y persiste el cambio temporal.
  Student toggleStudentAttendance(String studentId) {
    final student = getStudentDetail(studentId);
    final nextStatus = !student.isPresent;
    return registerAttendance(
      studentId: student.id,
      isPresent: nextStatus,
    );
  }

  /// Registra grupalmente la asistencia de todos los estudiantes (presentes o ausentes).
  List<Student> registerBulkAttendance({required bool isPresent}) {
    try {
      return _repository.updateAllAttendance(isPresent);
    } catch (_) {
      throw const AttendanceServiceException(
        title: 'Error en registro grupal',
        message: 'No se pudo aplicar el cambio grupal de asistencia.',
      );
    }
  }

  /// Filtra y busca estudiantes sin alterar los datos originales del repositorio.
  List<Student> filterStudents({
    String query = '',
    AttendanceFilter filter = AttendanceFilter.all,
  }) {
    final source = getCachedStudents();
    return source
        .where(
          (student) =>
              student.matchesFilter(filter) && student.matchesQuery(query),
        )
        .toList(growable: false);
  }

  /// Calcula el resumen estadístico de asistencia a partir de los datos reales del repositorio.
  AttendanceSummary getAttendanceSummary() {
    final students = getCachedStudents();
    return AttendanceSummary.fromStudents(students);
  }
}
