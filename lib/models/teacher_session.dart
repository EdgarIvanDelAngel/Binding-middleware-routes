/// Modelo de dominio enriquecido (Modelo Gordo) para la sesión del docente.
///
/// Contiene las reglas de validación de credenciales, derivación de nombre del docente
/// y estado de sesión para el inicio de sesión simulado.
class TeacherSession {
  final String email;
  final String teacherName;
  final bool isAuthenticated;

  TeacherSession._({
    required this.email,
    required this.teacherName,
    required this.isAuthenticated,
  });

  /// Valida las credenciales e instancia una sesión de docente válida.
  ///
  /// Lanza [FormatException] si los datos no cumplen las reglas del dominio.
  factory TeacherSession.authenticate({
    required String email,
    required String password,
    String? customName,
  }) {
    final normalizedEmail = email.trim();
    final normalizedPassword = password.trim();

    if (normalizedEmail.isEmpty || normalizedPassword.isEmpty) {
      throw const FormatException('Por favor, ingresa correo y contraseña');
    }

    if (!isValidEmail(normalizedEmail)) {
      throw const FormatException(
        'El formato del correo electrónico no es válido',
      );
    }

    final resolvedName = (customName != null && customName.trim().isNotEmpty)
        ? customName.trim()
        : deriveTeacherName(normalizedEmail);

    return TeacherSession._(
      email: normalizedEmail,
      teacherName: resolvedName,
      isAuthenticated: true,
    );
  }

  /// Verifica si una cadena cumple con un formato básico de correo electrónico.
  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    final atIndex = trimmed.indexOf('@');
    if (atIndex <= 0 || atIndex == trimmed.length - 1) {
      return false;
    }
    final domainPart = trimmed.substring(atIndex + 1);
    return domainPart.contains('.') && !domainPart.endsWith('.');
  }

  /// Deriva un nombre legible del docente a partir de su correo electrónico.
  static String deriveTeacherName(String email) {
    final localPart = email.split('@').first.trim();
    if (localPart.isEmpty) {
      return 'Docente Titular';
    }
    if (localPart.toLowerCase() == 'profesor') {
      return 'Prof. Titular Académico';
    }
    final parts = localPart
        .split(RegExp(r'[._\-]+'))
        .where((segment) => segment.isNotEmpty)
        .map(
          (segment) =>
              segment[0].toUpperCase() + segment.substring(1).toLowerCase(),
        )
        .toList();

    return parts.isEmpty ? 'Docente Titular' : 'Prof. ${parts.join(' ')}';
  }

  /// Etiqueta formateada para el encabezado de las vistas.
  String get displayHeader => 'Docente: $email';

  /// Etiqueta del estado de la sesión actual.
  String get sessionStatusLabel =>
      isAuthenticated ? 'Sesión activa' : 'Sesión cerrada';
}
