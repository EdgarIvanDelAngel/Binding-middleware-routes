import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:pantallas_navegacion/main.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('1. Modelo Gordo - Student, TeacherSession y AttendanceSummary', () {
    test('Student valida ID y nombre, filtra y gestiona asistencia', () {
      final student = Student(id: ' 10 ', name: '  Lucía Pérez  ');

      expect(student.id, '10');
      expect(student.name, 'Lucía Pérez');
      expect(student.isPresent, isFalse);
      expect(student.attendanceLabel, 'Ausente');
      expect(student.attendanceStateText, 'Estado: Ausente');
      expect(student.formattedEnrollmentId, 'Matrícula / ID: #10');

      expect(student.matchesQuery('lucía'), isTrue);
      expect(student.matchesQuery('#10'), isTrue);
      expect(student.matchesQuery('99'), isFalse);
      expect(student.matchesFilter(AttendanceFilter.absent), isTrue);
      expect(student.matchesFilter(AttendanceFilter.present), isFalse);

      student.markPresent();
      expect(student.isPresent, isTrue);
      expect(student.matchesFilter(AttendanceFilter.present), isTrue);

      student.toggleAttendance();
      expect(student.isPresent, isFalse);

      expect(() => Student(id: '', name: 'Ana'), throwsArgumentError);
      expect(() => Student(id: '1', name: 'A'), throwsArgumentError);
    });

    test('TeacherSession valida credenciales y deriva nombre del docente', () {
      final session = TeacherSession.authenticate(
        email: ' carlos.mendoza@colegio.com ',
        password: '123456',
      );
      expect(session.email, 'carlos.mendoza@colegio.com');
      expect(session.teacherName, 'Prof. Carlos Mendoza');
      expect(session.isAuthenticated, isTrue);
      expect(session.sessionStatusLabel, 'Sesión activa');

      expect(
        () => TeacherSession.authenticate(email: '', password: '123'),
        throwsFormatException,
      );
      expect(
        () => TeacherSession.authenticate(email: 'invalido', password: '123'),
        throwsFormatException,
      );
    });

    test('AttendanceSummary calcula totales y porcentajes reales', () {
      final students = <Student>[
        Student(id: '1', name: 'Ana García', isPresent: true),
        Student(id: '2', name: 'Carlos López', isPresent: false),
        Student(id: '3', name: 'María Rodríguez', isPresent: true),
        Student(id: '4', name: 'Juan Martínez', isPresent: true),
      ];

      final summary = AttendanceSummary.fromStudents(students);
      expect(summary.totalStudents, 4);
      expect(summary.presentStudents, 3);
      expect(summary.absentStudents, 1);
      expect(summary.attendancePercentage, 75.0);
      expect(summary.formattedPercentage, '75%');
    });
  });

  group('2. Repositorio, Servicio, Controladores GetX y Bindings', () {
    test(
        'InMemoryStudentRepository y AttendanceService gestionan cambios individuales, grupales y filtros sin alterar datos',
        () async {
      final repo = InMemoryStudentRepository(simulatedDelay: Duration.zero);
      final service = AttendanceService(
        repository: repo,
        loginDelay: Duration.zero,
      );

      expect(service.getAttendanceSummary().totalStudents, 5);
      expect(service.getAttendanceSummary().presentStudents, 3);

      // Filtro por nombre e ID sin alterar datos originales
      final byName = service.filterStudents(query: 'Carlos');
      expect(byName.length, 1);
      expect(byName.first.id, '2');

      final byId = service.filterStudents(query: '#4');
      expect(byId.length, 1);
      expect(byId.first.name, 'Juan Martínez');

      final onlyAbsent = service.filterStudents(
        filter: AttendanceFilter.absent,
      );
      expect(onlyAbsent.length, 2);
      expect(service.getCachedStudents().length, 5);

      // Registro grupal
      service.registerBulkAttendance(isPresent: true);
      expect(service.getAttendanceSummary().presentStudents, 5);
      expect(service.getAttendanceSummary().formattedPercentage, '100%');

      service.registerBulkAttendance(isPresent: false);
      expect(service.getAttendanceSummary().absentStudents, 5);
      expect(service.getAttendanceSummary().formattedPercentage, '0%');
    });

    test('Bindings registran dependencias sin duplicar instancias', () {
      LoginBinding().dependencies();
      final repo1 = Get.find<StudentRepository>();
      final service1 = Get.find<AttendanceService>();
      final loginCtrl1 = Get.find<LoginController>();

      DashboardBinding().dependencies();
      StudentBinding().dependencies();

      final repo2 = Get.find<StudentRepository>();
      final service2 = Get.find<AttendanceService>();
      final loginCtrl2 = Get.find<LoginController>();
      final attendanceCtrl = Get.find<AttendanceController>();

      expect(identical(repo1, repo2), isTrue);
      expect(identical(service1, service2), isTrue);
      expect(identical(loginCtrl1, loginCtrl2), isTrue);
      expect(attendanceCtrl.students.length, 5);
    });
  });

  group('3. Middleware, Routes y Flujo Completo en UI', () {
    testWidgets(
        'Protección de rutas con AuthMiddleware: redirige a /login si no hay sesión',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const AttendanceApp(initialRoute: AppRoutes.dashboard),
      );
      await tester.pumpAndSettle();

      // Al no existir sesión activa, el middleware redirige a /login
      expect(find.text('Ingreso al Sistema'), findsOneWidget);
      expect(find.text('Panel de Asistencia'), findsNothing);
    });

    testWidgets(
        'Flujo completo: Login -> Dashboard -> Lista (Búsqueda, Filtros, Error) -> Detalle -> Registro Grupal -> Perfil y Logout',
        (WidgetTester tester) async {
      await tester.pumpWidget(const AttendanceApp());

      // 1. Login simulado
      expect(find.text('Ingreso al Sistema'), findsOneWidget);
      await tester.tap(find.text('Iniciar Sesión'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 1));

      // 2. Acceso al Dashboard y verificación de estadísticas iniciales (3 presentes, 2 ausentes, 60%)
      expect(find.text('Panel de Asistencia'), findsOneWidget);
      expect(find.text('Total de Estudiantes'), findsOneWidget);
      expect(find.text('60%'), findsWidgets);

      // 3. Impedir que un usuario autenticado regrese a /login
      Get.toNamed(AppRoutes.login);
      await tester.pumpAndSettle();
      expect(find.text('Panel de Asistencia'), findsOneWidget);

      // 4. Navegación a la lista de estudiantes
      await tester.tap(find.text('Ver Lista de Estudiantes'));
      await tester.pumpAndSettle();

      expect(find.text('Control de Asistencia'), findsOneWidget);
      expect(find.text('Mostrando 5 de 5 estudiantes'), findsOneWidget);

      // 5. Búsqueda por nombre e ID y estado vacío
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'Carlos');
      await tester.pumpAndSettle();
      expect(find.text('Mostrando 1 de 5 estudiantes'), findsOneWidget);
      expect(find.text('Carlos López'), findsOneWidget);
      expect(find.text('Ana García'), findsNothing);

      await tester.enterText(searchField, 'InexistenteXYZ');
      await tester.pumpAndSettle();
      expect(find.text('No se encontraron coincidencias'), findsOneWidget);

      await tester.tap(find.text('Restablecer filtros'));
      await tester.pumpAndSettle();
      expect(find.text('Mostrando 5 de 5 estudiantes'), findsOneWidget);

      // 6. Filtros de asistencia (Presentes / Ausentes)
      await tester.tap(find.text('Ausentes'));
      await tester.pumpAndSettle();
      expect(find.text('Mostrando 2 de 5 estudiantes'), findsOneWidget);

      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();

      // 7. Navegación al detalle por ruta nombrada con parámetros/argumentos y sincronización
      await tester.tap(find.text('Carlos López'));
      await tester.pumpAndSettle();

      expect(find.text('Detalle del Alumno'), findsOneWidget);
      expect(find.text('Matrícula / ID: #2'), findsOneWidget);

      await tester.tap(find.text('Alternar Asistencia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar y Volver'));
      await tester.pumpAndSettle();

      // Carlos López ahora está presente (4 presentes de 5 -> 80%)
      expect(find.text('Control de Asistencia'), findsOneWidget);

      // 8. Estados de carga y error en la lista
      await tester.tap(find.byTooltip('Simular Error de Carga'));
      await tester.pump();
      expect(find.text('Sincronizando lista...'), findsOneWidget);

      await tester.pumpAndSettle(const Duration(milliseconds: 800));
      expect(find.text('Ocurrió un error al cargar la lista'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      await tester.pumpAndSettle(const Duration(milliseconds: 800));

      // 9. Registro grupal de asistencia con confirmación
      await tester.tap(find.text('Todos Presentes'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar registro grupal'), findsOneWidget);
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();

      // Regresar al Dashboard y verificar actualización inmediata al 100%
      Get.back();
      await tester.pumpAndSettle();
      expect(find.text('Panel de Asistencia'), findsOneWidget);
      expect(find.text('100%'), findsWidgets);

      // 10. Navegar al Perfil del Docente y Cerrar Sesión
      await tester.tap(find.byTooltip('Perfil del Docente'));
      await tester.pumpAndSettle();

      expect(find.text('Perfil del Docente'), findsOneWidget);
      expect(find.text('profesor@colegio.com'), findsWidgets);
      expect(find.text('Sesión activa'), findsWidgets);

      await tester.ensureVisible(find.text('Cerrar Sesión'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cerrar Sesión'));
      await tester.pumpAndSettle();

      // Verificar regreso al login y limpieza de sesión
      expect(find.text('Ingreso al Sistema'), findsOneWidget);
      expect(Get.find<AttendanceService>().isAuthenticated, isFalse);
    });
  });
}
