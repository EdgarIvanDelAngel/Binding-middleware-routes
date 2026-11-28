import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/attendance_controller.dart';
import '../controllers/login_controller.dart';
import '../models/student.dart';
import '../routes/app_routes.dart';

// ---------------------------------------------------------
// 3. LISTA DE ESTUDIANTES (BÚSQUEDA, FILTROS, CARGA Y ERROR)
// ---------------------------------------------------------
class StudentListScreen extends StatefulWidget {
  final String? teacherEmail;

  const StudentListScreen({
    super.key,
    this.teacherEmail,
  });

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AttendanceController>()) {
      _searchController.text = Get.find<AttendanceController>().searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmBulkAction(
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
        final resolvedEmail = widget.teacherEmail ??
            loginController.session?.email ??
            'profesor@colegio.com';

        return GetBuilder<AttendanceController>(
          builder: (controller) {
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
                      'Docente: $resolvedEmail',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.fact_check_outlined),
                    tooltip: 'Registro Grupal',
                    onPressed: () => Get.toNamed(AppRoutes.attendance),
                  ),
                  IconButton(
                    icon: const Icon(Icons.bug_report_outlined),
                    tooltip: 'Simular Error de Carga',
                    onPressed: () => controller.fetchStudents(forceError: true),
                  ),
                ],
              ),
              body: _buildBody(context, controller),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, AttendanceController controller) {
    // Vista de Carga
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

    // Vista de Error con botón de Reintentar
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

    final filteredStudents = controller.filteredStudents;
    final totalStudents = controller.students.length;

    return Column(
      children: [
        _buildSearchAndFiltersHeader(
          context,
          controller,
          filteredCount: filteredStudents.length,
          totalCount: totalStudents,
        ),
        Expanded(
          child: filteredStudents.isEmpty
              ? _buildEmptySearchState(context, controller)
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: filteredStudents.length,
                  itemBuilder: (context, index) {
                    final student = filteredStudents[index];
                    final isPresent = student.isPresent;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPresent
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            isPresent ? Icons.check : Icons.close,
                            color: isPresent
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                          ),
                        ),
                        title: Text(
                          student.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'ID: #${student.id} • ${student.attendanceStateText}',
                          style: TextStyle(
                            color: isPresent
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                          ),
                        ),
                        trailing: ActionChip(
                          avatar: Icon(
                            isPresent ? Icons.check_circle : Icons.cancel,
                            size: 18,
                            color: isPresent ? Colors.green : Colors.red,
                          ),
                          label: Text(student.attendanceLabel),
                          onPressed: () =>
                              controller.toggleAttendanceById(student.id),
                        ),
                        onTap: () {
                          controller.selectStudent(student.id);
                          Get.toNamed(
                            AppRoutes.studentDetail,
                            arguments: student.id,
                            parameters: <String, String>{'id': student.id},
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFiltersHeader(
    BuildContext context,
    AttendanceController controller, {
    required int filteredCount,
    required int totalCount,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: controller.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Buscar por nombre o ID (ej. Ana o #2)...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Limpiar búsqueda',
                      onPressed: () {
                        _searchController.clear();
                        controller.setSearchQuery('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AttendanceFilter.values.map((filter) {
                final isSelected = controller.selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(filter.label),
                    selected: isSelected,
                    onSelected: (_) => controller.setAttendanceFilter(filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Mostrando $filteredCount de $totalCount estudiantes',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _confirmBulkAction(
                      context,
                      controller,
                      markPresent: true,
                    ),
                    icon: const Icon(Icons.done_all, size: 16),
                    label: const Text('Todos Presentes'),
                  ),
                  TextButton.icon(
                    onPressed: () => _confirmBulkAction(
                      context,
                      controller,
                      markPresent: false,
                    ),
                    icon: const Icon(Icons.remove_done, size: 16),
                    label: const Text('Todos Ausentes'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearchState(
    BuildContext context,
    AttendanceController controller,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 60, color: Colors.grey.shade500),
            const SizedBox(height: 12),
            const Text(
              'No se encontraron coincidencias',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Intenta con otro nombre, identificador o cambia el filtro de asistencia.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                controller.clearFilters();
              },
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Restablecer filtros'),
            ),
          ],
        ),
      ),
    );
  }
}
