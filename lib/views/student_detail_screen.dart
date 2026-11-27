import 'package:flutter/material.dart';

import '../models/student.dart';
import '../providers/app_providers.dart';

// ---------------------------------------------------------
// 3. DETALLE DEL ESTUDIANTE
// ---------------------------------------------------------
class StudentDetailScreen extends StatefulWidget {
  final Student student;
  final ValueChanged<bool>? onAttendanceChanged;

  const StudentDetailScreen({
    super.key,
    required this.student,
    this.onAttendanceChanged,
  });

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late bool _currentAttendance;

  @override
  void initState() {
    super.initState();
    _currentAttendance = widget.student.isPresent;
  }

  void _updateAttendance(bool value) {
    setState(() {
      _currentAttendance = value;
    });
    // Delega la actualización en el controlador provisto y notifica al callback si existe
    final controller = AppProviders.attendanceControllerOf(context);
    controller.updateAttendance(widget.student.id, value);
    widget.onAttendanceChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppProviders.attendanceControllerOf(context);
    final currentStudent = controller.getStudentById(widget.student.id);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        // Asegura que al salir el estado final quede registrado en el repositorio temporal
        controller.updateAttendance(widget.student.id, _currentAttendance);
        widget.onAttendanceChanged?.call(_currentAttendance);
      },
      child: Scaffold(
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
                        backgroundColor: _currentAttendance
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(
                          Icons.person,
                          size: 54,
                          color: _currentAttendance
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
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _currentAttendance ? 'Presente' : 'Ausente',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _currentAttendance
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                          Switch(
                            value: _currentAttendance,
                            activeThumbColor: Colors.green,
                            onChanged: _updateAttendance,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 44,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _updateAttendance(!_currentAttendance),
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
                            Navigator.pop(context, _currentAttendance);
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
      ),
    );
  }
}
