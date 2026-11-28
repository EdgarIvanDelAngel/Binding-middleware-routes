import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/login_controller.dart';
import '../routes/app_routes.dart';

// ---------------------------------------------------------
// 6. PERFIL DEL DOCENTE Y GESTIÓN DE SESIÓN
// ---------------------------------------------------------
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _handleLogout(BuildContext context, LoginController controller) {
    controller.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder: (loginController) {
        final session = loginController.session;
        final teacherName = session?.teacherName ?? 'Prof. Titular Académico';
        final teacherEmail = session?.email ?? 'Sin correo registrado';
        final statusLabel = session?.sessionStatusLabel ?? 'Sesión cerrada';
        final isAuthenticated = loginController.isAuthenticated;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Perfil del Docente'),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor: Colors.indigo.shade100,
                          child: Icon(
                            Icons.person_pin,
                            size: 54,
                            color: Colors.indigo.shade800,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          teacherName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          teacherEmail,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade700,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isAuthenticated
                                ? Colors.green.shade50
                                : Colors.red.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isAuthenticated
                                  ? Colors.green.shade300
                                  : Colors.red.shade300,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isAuthenticated
                                    ? Icons.verified_user
                                    : Icons.lock_outline,
                                size: 18,
                                color: isAuthenticated
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isAuthenticated
                                      ? Colors.green.shade800
                                      : Colors.red.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 32),
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.badge_outlined),
                          title: const Text('Nombre del Docente'),
                          subtitle: Text(teacherName),
                        ),
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.email_outlined),
                          title: const Text('Correo Electrónico'),
                          subtitle: Text(teacherEmail),
                        ),
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.security_outlined),
                          title: const Text('Estado de Sesión'),
                          subtitle: Text(statusLabel),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                            ),
                            onPressed: () =>
                                _handleLogout(context, loginController),
                            icon: const Icon(Icons.logout),
                            label: const Text('Cerrar Sesión'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
