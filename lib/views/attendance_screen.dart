import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/attendance_controller.dart';
import '../routes/app_routes.dart';

// ---------------------------------------------------------
// 5. CENTRO DE REGISTRO GRUPAL Y RÁPIDO DE ASISTENCIA
// ---------------------------------------------------------
class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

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
    return GetBuilder<AttendanceController>(
      builder: (controller) {
        final summary = controller.summary;
        final students = controller.students;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Registro Grupal de Asistencia'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Resumen Actual del Grupo',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text(
                                'Asistencia: ${summary.formattedPercentage}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Total: ${summary.totalStudents} • Presentes: ${summary.presentStudents} • Ausentes: ${summary.absentStudents}',
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _confirmBulkAttendance(
                                  context,
                                  controller,
                                  markPresent: true,
                                ),
                                icon: const Icon(Icons.done_all),
                                label: const Text('Marcar Todos Presentes'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _confirmBulkAttendance(
                                  context,
                                  controller,
                                  markPresent: false,
                                ),
                                icon: const Icon(Icons.remove_done),
                                label: const Text('Marcar Todos Ausentes'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final isPresent = student.isPresent;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: SwitchListTile(
                          secondary: CircleAvatar(
                            backgroundColor: isPresent
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            child: Text(
                              '#${student.id}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isPresent
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                              ),
                            ),
                          ),
                          title: Text(
                            student.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            student.attendanceStateText,
                            style: TextStyle(
                              color: isPresent
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                          value: isPresent,
                          onChanged: (value) =>
                              controller.updateAttendance(student.id, value),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.students),
                  icon: const Icon(Icons.list),
                  label: const Text('Ir a Búsqueda y Lista de Estudiantes'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
