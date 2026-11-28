import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/login_binding.dart';
import 'routes/app_routes.dart';

export 'bindings/dashboard_binding.dart';
export 'bindings/login_binding.dart';
export 'bindings/student_binding.dart';
export 'controllers/attendance_controller.dart';
export 'controllers/login_controller.dart';
export 'middleware/auth_middleware.dart';
export 'models/attendance_summary.dart';
export 'models/student.dart';
export 'models/teacher_session.dart';
export 'repositories/student_repository.dart';
export 'routes/app_routes.dart';
export 'services/attendance_service.dart';
export 'views/attendance_screen.dart';
export 'views/dashboard_screen.dart';
export 'views/login_screen.dart';
export 'views/profile_screen.dart';
export 'views/student_detail_screen.dart';
export 'views/student_list_screen.dart';

void main() {
  runApp(const AttendanceApp());
}

// ---------------------------------------------------------
// APLICACIÓN PRINCIPAL CON GETX, BINDINGS, MIDDLEWARE Y ROUTES
// ---------------------------------------------------------
class AttendanceApp extends StatelessWidget {
  final String initialRoute;

  const AttendanceApp({
    super.key,
    this.initialRoute = AppRoutes.login,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Control de Asistencia',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
      ),
      initialBinding: LoginBinding(),
      initialRoute: initialRoute,
      getPages: AppRoutes.pages,
    );
  }
}
