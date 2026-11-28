import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/login_controller.dart';
import '../models/attendance_summary.dart';
import '../routes/app_routes.dart';

// ---------------------------------------------------------
// 2. DASHBOARD PRINCIPAL DE ASISTENCIA
// ---------------------------------------------------------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _confirmBulkAttendance(
    BuildContext context,
    AttendanceController controller, {
    required bool markPresent,
  }) async {
    final actionText = markPresent ? 'presentes' : 'ausentes';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar registro grupal'),
        content: Text(
          '¿Deseas marcar a todos los estudiantes como $actionText?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    controller.markAllStudents(isPresent: markPresent);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          markPresent
              ? 'Se marcó a todos los estudiantes como Presentes.'
              : 'Se marcó a todos los estudiantes como Ausentes.',
        ),
        backgroundColor: markPresent ? Colors.green.shade700 : Colors.indigo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LoginController>(
      builder: (loginController) {
        final session = loginController.session;
        final teacherEmail = session?.email ?? 'profesor@colegio.com';
        final teacherName = session?.teacherName ?? 'Prof. Titular Académico';

        return GetBuilder<AttendanceController>(
          builder: (attendanceController) {
            final summary = attendanceController.summary;

            return Scaffold(
              appBar: AppBar(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Panel de Asistencia',
                      style: TextStyle(fontSize: 18),
                    ),
                    Text(
                      'Docente: $teacherEmail',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.list_alt_outlined),
                    tooltip: 'Lista de Estudiantes',
                    onPressed: () => Get.toNamed(AppRoutes.students),
                  ),
                  IconButton(
                    icon: const Icon(Icons.account_circle_outlined),
                    tooltip: 'Perfil del Docente',
                    onPressed: () => Get.toNamed(AppRoutes.profile),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildWelcomeBanner(context, teacherName, summary),
                        const SizedBox(height: 16),
                        _buildMetricsGrid(context, summary),
                        const SizedBox(height: 16),
                        _buildAttendanceProgressCard(context, summary),
                        const SizedBox(height: 20),
                        Text(
                          'Acciones Rápidas y Navegación',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        _buildNavigationActions(context, attendanceController),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildWelcomeBanner(
    BuildContext context,
    String teacherName,
    AttendanceSummary summary,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: colorScheme.primaryContainer.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: colorScheme.primary,
              child: Icon(
                Icons.analytics_outlined,
                color: colorScheme.onPrimary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teacherName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    summary.statusSummaryText,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, AttendanceSummary summary) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _MetricCard(
          title: 'Total de Estudiantes',
          value: '${summary.totalStudents}',
          icon: Icons.groups_outlined,
          color: Colors.indigo,
        ),
        _MetricCard(
          title: 'Estudiantes Presentes',
          value: '${summary.presentStudents}',
          icon: Icons.check_circle_outline,
          color: Colors.green.shade700,
        ),
        _MetricCard(
          title: 'Estudiantes Ausentes',
          value: '${summary.absentStudents}',
          icon: Icons.cancel_outlined,
          color: Colors.red.shade700,
        ),
        _MetricCard(
          title: 'Porcentaje Asistencia',
          value: summary.formattedPercentage,
          icon: Icons.pie_chart_outline,
          color: Colors.teal.shade700,
        ),
      ],
    );
  }

  Widget _buildAttendanceProgressCard(
    BuildContext context,
    AttendanceSummary summary,
  ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Indicador de Asistencia del Grupo',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  summary.formattedPercentage,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.indigo.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: summary.attendanceRatio,
                minHeight: 12,
                backgroundColor: Colors.red.shade100,
                valueColor:
                    AlwaysStoppedAnimation<Color>(Colors.green.shade600),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Presentes: ${summary.presentStudents}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Ausentes: ${summary.absentStudents}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationActions(
    BuildContext context,
    AttendanceController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.students),
          icon: const Icon(Icons.people_alt_outlined),
          label: const Text('Ver Lista de Estudiantes'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.attendance),
          icon: const Icon(Icons.fact_check_outlined),
          label: const Text('Centro de Registro Grupal de Asistencia'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmBulkAttendance(
                  context,
                  controller,
                  markPresent: true,
                ),
                icon: const Icon(Icons.done_all, color: Colors.green),
                label: const Text('Todos Presentes'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _confirmBulkAttendance(
                  context,
                  controller,
                  markPresent: false,
                ),
                icon: const Icon(Icons.remove_done, color: Colors.red),
                label: const Text('Todos Ausentes'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () => Get.toNamed(AppRoutes.profile),
          icon: const Icon(Icons.person_outline),
          label: const Text('Perfil del Docente y Sesión'),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 162,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
