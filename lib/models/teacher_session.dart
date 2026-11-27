/// Modelo de dominio enriquecido (Modelo Gordo) para la sesión del docente.
///
/// Contiene las reglas de validación de credenciales del inicio de sesión simulado.
class TeacherSession {
  final String email;

  TeacherSession._({required this.email});

  /// Valida las credenciales e instancia una sesión de docente válida.
  ///
  /// Lanza [FormatException] si los datos no cumplen las reglas del dominio.
  factory TeacherSession.authenticate({
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim();
    final normalizedPassword = password.trim();

    if (normalizedEmail.isEmpty || normalizedPassword.isEmpty) {
      throw const FormatException('Por favor, ingresa correo y contraseña');
    }

    if (!isValidEmail(normalizedEmail)) {
      throw const FormatException(
          'El formato del correo electrónico no es válido');
    }

    return TeacherSession._(email: normalizedEmail);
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

  /// Etiqueta formateada para el encabezado de las vistas.
  String get displayHeader => 'Docente: $email';
}
