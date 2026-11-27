import 'package:flutter/material.dart';

import 'providers/app_providers.dart';
import 'views/login_screen.dart';

export 'controllers/attendance_controller.dart';
export 'controllers/login_controller.dart';
export 'models/student.dart';
export 'models/teacher_session.dart';
export 'providers/app_providers.dart';
export 'repositories/student_repository.dart';
export 'services/attendance_service.dart';
export 'views/login_screen.dart';
export 'views/student_detail_screen.dart';
export 'views/student_list_screen.dart';

void main() {
  runApp(const AttendanceApp());
}

// ---------------------------------------------------------
// APLICACIÓN PRINCIPAL
// ---------------------------------------------------------
class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Control de Asistencia',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.light,
          ),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
