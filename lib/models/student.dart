/// Estado de asistencia de un estudiante en el dominio.
enum AttendanceStatus {
  present,
  absent;

  bool get isPresent => this == AttendanceStatus.present;

  String get label => isPresent ? 'Presente' : 'Ausente';

  String get stateDescription => 'Estado: $label';

  AttendanceStatus toggled() =>
      isPresent ? AttendanceStatus.absent : AttendanceStatus.present;

  static AttendanceStatus fromBool(bool isPresent) =>
      isPresent ? AttendanceStatus.present : AttendanceStatus.absent;
}

/// Filtro de dominio para el estado de asistencia en listados.
enum AttendanceFilter {
  all,
  present,
  absent;

  String get label {
    switch (this) {
      case AttendanceFilter.all:
        return 'Todos';
      case AttendanceFilter.present:
        return 'Presentes';
      case AttendanceFilter.absent:
        return 'Ausentes';
    }
  }
}

/// Modelo de dominio enriquecido (Modelo Gordo) para Estudiante.
///
/// Concentra la información del estudiante, su estado de asistencia,
/// las validaciones de integridad, filtros de búsqueda y comportamientos de negocio.
class Student {
  final String id;
  final String name;
  AttendanceStatus _status;

  Student({
    required String id,
    required String name,
    bool isPresent = false,
    AttendanceStatus? status,
  })  : id = _validateId(id),
        name = _validateName(name),
        _status = status ?? AttendanceStatus.fromBool(isPresent);

  static String _validateId(String rawId) {
    final trimmed = rawId.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError(
        'El identificador del estudiante no puede estar vacío.',
      );
    }
    return trimmed;
  }

  static String _validateName(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('El nombre del estudiante no puede estar vacío.');
    }
    if (trimmed.length < 2) {
      throw ArgumentError(
        'El nombre del estudiante debe tener al menos 2 caracteres.',
      );
    }
    return trimmed;
  }

  /// Estado de asistencia actual como enumeración de dominio.
  AttendanceStatus get status => _status;

  /// Indicador booleano de presencia para compatibilidad y consultas rápidas.
  bool get isPresent => _status.isPresent;

  /// Actualiza el estado de asistencia mediante un valor booleano.
  set isPresent(bool value) {
    updateAttendance(value);
  }

  /// Etiqueta de negocio del estado de asistencia ('Presente' / 'Ausente').
  String get attendanceLabel => _status.label;

  /// Descripción formateada del estado ('Estado: Presente' / 'Estado: Ausente').
  String get attendanceStateText => _status.stateDescription;

  /// Identificador o matrícula formateada para presentación ('Matrícula / ID: #1').
  String get formattedEnrollmentId => 'Matrícula / ID: #$id';

  /// Regla de negocio: marca al estudiante como presente.
  void markPresent() {
    _status = AttendanceStatus.present;
  }

  /// Regla de negocio: marca al estudiante como ausente.
  void markAbsent() {
    _status = AttendanceStatus.absent;
  }

  /// Regla de negocio: actualiza la asistencia al estado indicado.
  void updateAttendance(bool present) {
    _status = AttendanceStatus.fromBool(present);
  }

  /// Regla de negocio: alterna el estado de asistencia actual y devuelve el nuevo valor.
  bool toggleAttendance() {
    _status = _status.toggled();
    return _status.isPresent;
  }

  /// Verifica si el estudiante coincide con el identificador proporcionado.
  bool hasId(String candidateId) => id == candidateId.trim();

  /// Regla de negocio: verifica si el estudiante coincide con un término de búsqueda
  /// por nombre o por identificador (incluyendo búsqueda con prefijo '#').
  bool matchesQuery(String rawQuery) {
    final query = rawQuery.trim().toLowerCase();
    if (query.isEmpty) return true;

    final normalizedIdQuery =
        query.startsWith('#') ? query.substring(1).trim() : query;

    final matchesName = name.toLowerCase().contains(query);
    final matchesId = normalizedIdQuery.isNotEmpty &&
        id.toLowerCase().contains(normalizedIdQuery);

    return matchesName || matchesId;
  }

  /// Regla de negocio: verifica si el estudiante cumple con el filtro de asistencia.
  bool matchesFilter(AttendanceFilter filter) {
    switch (filter) {
      case AttendanceFilter.all:
        return true;
      case AttendanceFilter.present:
        return isPresent;
      case AttendanceFilter.absent:
        return !isPresent;
    }
  }

  /// Crea una copia independiente del estudiante preservando sus reglas de dominio.
  Student copyWith({
    String? id,
    String? name,
    bool? isPresent,
    AttendanceStatus? status,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ??
          (isPresent != null ? AttendanceStatus.fromBool(isPresent) : _status),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Student &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          _status == other._status;

  @override
  int get hashCode => Object.hash(id, name, _status);
}
