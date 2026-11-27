import 'package:flutter/material.dart';

import '../controllers/attendance_controller.dart';
import '../providers/app_providers.dart';
import 'student_detail_screen.dart';

// ---------------------------------------------------------
// 2. LISTA DE ESTUDIANTES (ESTADO COMPARTIDO, CARGA Y ERROR)
// ---------------------------------------------------------
class StudentListScreen extends StatefulWidget {
  // Recibe los datos del usuario logueado por constructor
  final String teacherEmail;

  const StudentListScreen({
    super.key,
    required this.teacherEmail,
  });

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  @override
  Widget build(BuildContext context) {
    final controller = AppProviders.attendanceControllerOf(context);

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Control de Asistencia',
                  style: TextStyle(fontSize: 18),
                ),
                Text(
                  'Docente: ${widget.teacherEmail}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bug_report_outlined),
                tooltip: 'Simular Error de Carga',
                onPressed: () => controller.fetchStudents(forceError: true),
              ),
            ],
          ),
          body: _buildBody(controller),
        );
      },
    );
  }

  Widget _buildBody(AttendanceController controller) {
    // 4. Vista de Carga
    if (controller.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Sincronizando lista...'),
          ],
        ),
      );
    }

    // 4. Vista de Error con botón de Reintentar
    if (controller.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                controller.errorTitle,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => controller.fetchStudents(forceError: false),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    final students = controller.students;

    // Vista normal: Lista de estudiantes
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: students.length,
      itemBuilder: (context, index) {
        final student = students[index];
        final isPresent = student.isPresent;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  isPresent ? Colors.green.shade100 : Colors.red.shade100,
              child: Icon(
                isPresent ? Icons.check : Icons.close,
                color: isPresent ? Colors.green.shade800 : Colors.red.shade800,
              ),
            ),
            title: Text(
              student.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              student.attendanceStateText,
              style: TextStyle(
                color: isPresent ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
            trailing: ActionChip(
              avatar: Icon(
                isPresent ? Icons.check_circle : Icons.cancel,
                size: 18,
                color: isPresent ? Colors.green : Colors.red,
              ),
              label: Text(student.attendanceLabel),
              onPressed: () => controller.toggleAttendanceById(student.id),
            ),
            onTap: () async {
              // 3. Paso de datos al Detalle por constructor y retorno sincronizado
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => StudentDetailScreen(
                    student: student,
                    onAttendanceChanged: (newStatus) {
                      controller.updateAttendance(student.id, newStatus);
                    },
                  ),
                ),
              );

              // Si regresa con un nuevo valor y el widget sigue montado, actualizamos estado
              if (result != null && mounted) {
                controller.updateAttendance(student.id, result);
              }
            },
          ),
        );
      },
    );
  }
}
