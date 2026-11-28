import '../models/student.dart';

/// Contrato del repositorio de estudiantes.
///
/// Abstrae el origen y almacenamiento temporal de los datos de asistencia.
abstract class StudentRepository {
  /// Consulta la lista de estudiantes.
  ///
  /// Si [forceError] es `true`, simula un fallo en la fuente de datos.
  Future<List<Student>> getStudents({bool forceError = false});

  /// Obtiene el detalle de un estudiante por su [id].
  Student? getStudentById(String id);

  /// Actualiza y guarda temporalmente el estado de asistencia de un estudiante.
  Student updateAttendance(String studentId, bool isPresent);

  /// Actualiza y guarda temporalmente el estado de asistencia de todos los estudiantes.
  List<Student> updateAllAttendance(bool isPresent);

  /// Recupera la lista actual con todos los cambios guardados temporalmente.
  List<Student> getTemporaryChanges();

  /// Recupera el mapa de cambios temporales por identificador de estudiante.
  Map<String, bool> getTemporaryAttendanceSnapshot();
}

/// Implementación en memoria del repositorio de estudiantes.
///
/// Conserva el almacenamiento temporal durante el ciclo de vida de la aplicación
/// sin utilizar bases de datos externas, Hive ni SQLite.
class InMemoryStudentRepository implements StudentRepository {
  final Duration simulatedDelay;
  final List<Student> _students;
  final Map<String, bool> _temporaryChanges = <String, bool>{};

  InMemoryStudentRepository({
    this.simulatedDelay = const Duration(milliseconds: 700),
    List<Student>? initialStudents,
  }) : _students = (initialStudents ?? _defaultStudents())
            .map((student) => student.copyWith())
            .toList();

  static List<Student> _defaultStudents() => <Student>[
        Student(id: '1', name: 'Ana García', isPresent: true),
        Student(id: '2', name: 'Carlos López', isPresent: false),
        Student(id: '3', name: 'María Rodríguez', isPresent: true),
        Student(id: '4', name: 'Juan Martínez', isPresent: false),
        Student(id: '5', name: 'Sofía Hernández', isPresent: true),
      ];

  @override
  Future<List<Student>> getStudents({bool forceError = false}) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }

    if (forceError) {
      throw StateError('No se pudo conectar con el servidor escolar.');
    }

    return getTemporaryChanges();
  }

  @override
  Student? getStudentById(String id) {
    final normalizedId = id.trim();
    for (final student in _students) {
      if (student.hasId(normalizedId)) {
        return student;
      }
    }
    return null;
  }

  @override
  Student updateAttendance(String studentId, bool isPresent) {
    final student = getStudentById(studentId);
    if (student == null) {
      throw ArgumentError(
        'No se encontró el estudiante con ID "$studentId".',
      );
    }

    student.updateAttendance(isPresent);
    _temporaryChanges[student.id] = student.isPresent;
    return student;
  }

  @override
  List<Student> updateAllAttendance(bool isPresent) {
    for (final student in _students) {
      student.updateAttendance(isPresent);
      _temporaryChanges[student.id] = student.isPresent;
    }
    return List<Student>.unmodifiable(_students);
  }

  @override
  List<Student> getTemporaryChanges() {
    for (final student in _students) {
      final savedStatus = _temporaryChanges[student.id];
      if (savedStatus != null) {
        student.updateAttendance(savedStatus);
      }
    }
    return List<Student>.unmodifiable(_students);
  }

  @override
  Map<String, bool> getTemporaryAttendanceSnapshot() {
    return Map<String, bool>.unmodifiable(_temporaryChanges);
  }
}
