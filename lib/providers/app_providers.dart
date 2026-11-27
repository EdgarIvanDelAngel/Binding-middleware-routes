import 'package:flutter/widgets.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/login_controller.dart';
import '../repositories/student_repository.dart';
import '../services/attendance_service.dart';

/// Contenedor e inyector de dependencias de la aplicación (Providers).
///
/// Centraliza la creación y acceso a instancias únicas de:
/// - [StudentRepository]
/// - [AttendanceService]
/// - [LoginController]
/// - [AttendanceController]
///
/// Utiliza mecanismos nativos del SDK de Flutter ([InheritedWidget]) para evitar
/// paquetes externos adicionales y garantizar instancias compartidas coherentes.
class AppProviders extends StatefulWidget {
  final Widget child;
  final StudentRepository? studentRepository;
  final AttendanceService? attendanceService;
  final LoginController? loginController;
  final AttendanceController? attendanceController;

  const AppProviders({
    super.key,
    required this.child,
    this.studentRepository,
    this.attendanceService,
    this.loginController,
    this.attendanceController,
  });

  /// Obtiene el contenedor de dependencias activo en el árbol de widgets.
  static AppDependencyScope of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppDependencyScope>();
    if (scope == null) {
      throw FlutterError(
        'AppProviders no fue encontrado en el árbol de widgets. '
        'Asegúrate de envolver MaterialApp o la vista con AppProviders.',
      );
    }
    return scope;
  }

  /// Acceso directo al repositorio de estudiantes.
  static StudentRepository repositoryOf(BuildContext context) =>
      of(context).studentRepository;

  /// Acceso directo al servicio de asistencia.
  static AttendanceService serviceOf(BuildContext context) =>
      of(context).attendanceService;

  /// Acceso directo al controlador de inicio de sesión.
  static LoginController loginControllerOf(BuildContext context) =>
      of(context).loginController;

  /// Acceso directo al controlador de asistencia.
  static AttendanceController attendanceControllerOf(BuildContext context) =>
      of(context).attendanceController;

  @override
  State<AppProviders> createState() => _AppProvidersState();
}

class _AppProvidersState extends State<AppProviders> {
  late final StudentRepository _studentRepository;
  late final AttendanceService _attendanceService;
  late final LoginController _loginController;
  late final AttendanceController _attendanceController;
  late final bool _ownsLoginController;
  late final bool _ownsAttendanceController;

  @override
  void initState() {
    super.initState();
    _studentRepository =
        widget.studentRepository ?? InMemoryStudentRepository();
    _attendanceService = widget.attendanceService ??
        AttendanceService(repository: _studentRepository);

    _ownsLoginController = widget.loginController == null;
    _loginController =
        widget.loginController ?? LoginController(service: _attendanceService);

    _ownsAttendanceController = widget.attendanceController == null;
    _attendanceController = widget.attendanceController ??
        AttendanceController(service: _attendanceService);
  }

  @override
  void dispose() {
    if (_ownsLoginController) {
      _loginController.dispose();
    }
    if (_ownsAttendanceController) {
      _attendanceController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDependencyScope(
      studentRepository: _studentRepository,
      attendanceService: _attendanceService,
      loginController: _loginController,
      attendanceController: _attendanceController,
      child: widget.child,
    );
  }
}

/// Scope inmutable que expone las dependencias en el árbol de widgets.
class AppDependencyScope extends InheritedWidget {
  final StudentRepository studentRepository;
  final AttendanceService attendanceService;
  final LoginController loginController;
  final AttendanceController attendanceController;

  const AppDependencyScope({
    super.key,
    required this.studentRepository,
    required this.attendanceService,
    required this.loginController,
    required this.attendanceController,
    required super.child,
  });

  @override
  bool updateShouldNotify(AppDependencyScope oldWidget) {
    return studentRepository != oldWidget.studentRepository ||
        attendanceService != oldWidget.attendanceService ||
        loginController != oldWidget.loginController ||
        attendanceController != oldWidget.attendanceController;
  }
}
