import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/attendance_controller.dart';
import '../models/student.dart';

// ---------------------------------------------------------
// 4. DETALLE DEL ESTUDIANTE
// ---------------------------------------------------------
class StudentDetailScreen extends StatelessWidget {
  final Student? student;
  final String? studentId;
  final ValueChanged<bool>? onAttendanceChanged;

  const StudentDetailScreen({
    super.key,
    this.student,
    this.studentId,
    this.onAttendanceChanged,
  });

  String _resolveStudentId(AttendanceController controller) {
    if (studentId != null && studentId!.trim().isNotEmpty) {
      return studentId!.trim();
    }
    if (student != null) {
      return student!.id;
    }
    final paramId = Get.parameters['id'];
    if (paramId != null && paramId.trim().isNotEmpty) {
      return paramId.trim();
    }
    final args = Get.arguments;
    if (args is String && args.trim().isNotEmpty) {
      return args.trim();
    }
    if (args is Student) {
      return args.id;
    }
    if (args is Map && args['id'] != null) {
      return args['id'].toString();
    }
    return controller.selectedStudentId ??
        (controller.students.isNotEmpty ? controller.students.first.id : '1');
  }

  void _updateAttendance(
    AttendanceController controller,
    String targetId,
    bool value,
  ) {
    controller.updateAttendance(targetId, value);
    onAttendanceChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AttendanceController>(
      builder: (controller) {
        final resolvedId = _resolveStudentId(controller);
        final currentStudent = controller.getStudentById(resolvedId);
        final currentAttendance = currentStudent.isPresent;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle del Alumno'),
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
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
                          backgroundColor: currentAttendance
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            Icons.person,
                            size: 54,
                            color: currentAttendance
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          currentStudent.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentStudent.formattedEnrollmentId,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                        ),
                        const Divider(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              currentStudent.attendanceLabel,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: currentAttendance
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                            Switch(
                              value: currentAttendance,
                              activeThumbColor: Colors.green,
                              onChanged: (value) => _updateAttendance(
                                controller,
                                currentStudent.id,
                                value,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: () => _updateAttendance(
                              controller,
                              currentStudent.id,
                              !currentAttendance,
                            ),
                            icon: const Icon(Icons.swap_horiz),
                            label: const Text('Alternar Asistencia'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: FilledButton(
                            onPressed: () {
                              Get.back(result: currentAttendance);
                            },
                            child: const Text('Guardar y Volver'),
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
