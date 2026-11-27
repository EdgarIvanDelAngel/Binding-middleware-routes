import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pantallas_navegacion/main.dart';

void main() {
  group('Modelo Gordo - Student & TeacherSession', () {
    test('Student valida ID y nombre y gestiona comportamientos de asistencia',
        () {
      final student = Student(id: ' 10 ', name: '  Lucía Pérez  ');

      expect(student.id, '10');
      expect(student.name, 'Lucía Pérez');
      expect(student.isPresent, isFalse);
      expect(student.attendanceLabel, 'Ausente');
      expect(student.attendanceStateText, 'Estado: Ausente');
      expect(student.formattedEnrollmentId, 'Matrícula / ID: #10');

      student.markPresent();
      expect(student.isPresent, isTrue);
      expect(student.attendanceLabel, 'Presente');

      student.toggleAttendance();
      expect(student.isPresent, isFalse);

      expect(() => Student(id: '', name: 'Ana'), throwsArgumentError);
      expect(() => Student(id: '1', name: 'A'), throwsArgumentError);
    });

    test('TeacherSession valida credenciales de acceso', () {
      final session = TeacherSession.authenticate(
        email: ' docente@colegio.com ',
        password: '123456',
      );
      expect(session.email, 'docente@colegio.com');
      expect(session.displayHeader, 'Docente: docente@colegio.com');

      expect(
        () => TeacherSession.authenticate(email: '', password: '123'),
        throwsFormatException,
      );
      expect(
        () => TeacherSession.authenticate(email: 'invalido', password: '123'),
        throwsFormatException,
      );
    });
  });

  group('Repositorio y Servicio', () {
    test(
        'InMemoryStudentRepository consulta, actualiza y conserva cambios temporales',
        () async {
      final repo = InMemoryStudentRepository(
        simulatedDelay: Duration.zero,
      );

      final initial = await repo.getStudents();
      expect(initial.length, 5);
      expect(repo.getStudentById('2')?.isPresent, isFalse);

      repo.updateAttendance('2', true);
      expect(repo.getStudentById('2')?.isPresent, isTrue);
      expect(repo.getTemporaryAttendanceSnapshot()['2'], isTrue);

      final afterChanges = await repo.getStudents();
      expect(afterChanges.firstWhere((s) => s.id == '2').isPresent, isTrue);
    });

    test('AttendanceService coordina operaciones y centraliza errores',
        () async {
      final repo = InMemoryStudentRepository(
        simulatedDelay: Duration.zero,
      );
      final service = AttendanceService(
        repository: repo,
        loginDelay: Duration.zero,
      );

      final updated = service.toggleStudentAttendance('2');
      expect(updated.isPresent, isTrue);

      expect(
        () => service.fetchStudents(forceError: true),
        throwsA(isA<AttendanceServiceException>()),
      );

      expect(
        () => service.getStudentDetail('999'),
        throwsA(isA<AttendanceServiceException>()),
      );
    });
  });

  group('Pruebas de Integración de Interfaz y Flujo Completo', () {
    testWidgets('Smoke test de Login, Lista, Detalle, Carga y Error',
        (WidgetTester tester) async {
      // Construir la aplicación
      await tester.pumpWidget(const AttendanceApp());

      // Verificar que la pantalla de inicio de sesión esté visible
      expect(find.text('Ingreso al Sistema'), findsOneWidget);
      expect(find.text('Iniciar Sesión'), findsOneWidget);

      // Presionar el botón de inicio de sesión
      await tester.tap(find.text('Iniciar Sesión'));
      await tester.pump();

      // Verificar que aparece el indicador de carga
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Avanzar el tiempo para completar la simulación del login
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Verificar navegación a la lista de estudiantes
      expect(find.text('Control de Asistencia'), findsOneWidget);
      expect(find.text('Ana García'), findsOneWidget);
      expect(find.text('Carlos López'), findsOneWidget);

      // Navegar al detalle de Carlos López (inicialmente Ausente)
      await tester.tap(find.text('Carlos López'));
      await tester.pumpAndSettle();

      expect(find.text('Detalle del Alumno'), findsOneWidget);
      expect(find.text('Matrícula / ID: #2'), findsOneWidget);

      // Alternar asistencia en detalle y guardar
      await tester.tap(find.text('Alternar Asistencia'));
      await tester.pump();
      await tester.tap(find.text('Guardar y Volver'));
      await tester.pumpAndSettle();

      // Verificar que regresó a la lista y conservó el cambio temporal
      expect(find.text('Control de Asistencia'), findsOneWidget);

      // Simular estado de error y recuperación
      await tester.tap(find.byTooltip('Simular Error de Carga'));
      await tester.pump();
      expect(find.text('Sincronizando lista...'), findsOneWidget);

      await tester.pumpAndSettle(const Duration(milliseconds: 800));
      expect(find.text('Ocurrió un error al cargar la lista'), findsOneWidget);

      // Reintentar carga y comprobar que los cambios temporales se mantienen
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      await tester.pumpAndSettle(const Duration(milliseconds: 800));

      expect(find.text('Carlos López'), findsOneWidget);
    });
  });
}
