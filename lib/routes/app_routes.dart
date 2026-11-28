import 'package:get/get.dart';

import '../bindings/dashboard_binding.dart';
import '../bindings/login_binding.dart';
import '../bindings/student_binding.dart';
import '../middleware/auth_middleware.dart';
import '../views/attendance_screen.dart';
import '../views/dashboard_screen.dart';
import '../views/login_screen.dart';
import '../views/profile_screen.dart';
import '../views/student_detail_screen.dart';
import '../views/student_list_screen.dart';

/// Nombres de rutas constantes y definición centralizada de páginas con GetX.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String students = '/students';
  static const String studentDetail = '/student-detail';
  static const String attendance = '/attendance';
  static const String profile = '/profile';

  /// Lista centralizada de páginas con sus respectivos Bindings y Middleware.
  static List<GetPage<dynamic>> get pages => <GetPage<dynamic>>[
        GetPage<dynamic>(
          name: login,
          page: () => const LoginScreen(),
          binding: LoginBinding(),
          middlewares: <GetMiddleware>[AuthMiddleware()],
        ),
        GetPage<dynamic>(
          name: dashboard,
          page: () => const DashboardScreen(),
          binding: DashboardBinding(),
          middlewares: <GetMiddleware>[AuthMiddleware()],
        ),
        GetPage<dynamic>(
          name: students,
          page: () => const StudentListScreen(),
          binding: StudentBinding(),
          middlewares: <GetMiddleware>[AuthMiddleware()],
        ),
        GetPage<dynamic>(
          name: studentDetail,
          page: () => const StudentDetailScreen(),
          binding: StudentBinding(),
          middlewares: <GetMiddleware>[AuthMiddleware()],
        ),
        GetPage<dynamic>(
          name: attendance,
          page: () => const AttendanceScreen(),
          binding: StudentBinding(),
          middlewares: <GetMiddleware>[AuthMiddleware()],
        ),
        GetPage<dynamic>(
          name: profile,
          page: () => const ProfileScreen(),
          binding: DashboardBinding(),
          middlewares: <GetMiddleware>[AuthMiddleware()],
        ),
      ];
}
