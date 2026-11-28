import 'student.dart';

/// Modelo de dominio enriquecido (Modelo Gordo) para las métricas y resumen
/// de asistencia académica mostradas en el Dashboard.
class AttendanceSummary {
  final int totalStudents;
  final int presentStudents;
  final int absentStudents;

  const AttendanceSummary({
    required this.totalStudents,
    required this.presentStudents,
    required this.absentStudents,
  });

  /// Calcula el resumen de asistencia a partir de una lista real de estudiantes.
  factory AttendanceSummary.fromStudents(List<Student> students) {
    final total = students.length;
    final present = students.where((student) => student.isPresent).length;
    final absent = total - present;

    return AttendanceSummary(
      totalStudents: total,
      presentStudents: present,
      absentStudents: absent,
    );
  }

  /// Proporción de asistencia en rango `0.0` a `1.0` para indicadores gráficos.
  double get attendanceRatio =>
      totalStudents == 0 ? 0.0 : presentStudents / totalStudents;

  /// Porcentaje de asistencia en rango `0.0` a `100.0`.
  double get attendancePercentage => attendanceRatio * 100.0;

  /// Porcentaje formateado para tarjetas e indicadores ('60%', '100%', etc.).
  String get formattedPercentage => '${attendancePercentage.round()}%';

  /// Indica si todos los estudiantes están marcados como presentes.
  bool get allPresent => totalStudents > 0 && presentStudents == totalStudents;

  /// Indica si todos los estudiantes están marcados como ausentes.
  bool get allAbsent => totalStudents > 0 && absentStudents == totalStudents;

  /// Mensaje descriptivo del estado general del grupo.
  String get statusSummaryText {
    if (totalStudents == 0) {
      return 'Sin estudiantes registrados en el grupo.';
    }
    if (allPresent) {
      return 'Asistencia completa registrada ($presentStudents de $totalStudents).';
    }
    if (allAbsent) {
      return 'Ningún estudiante marcado como presente.';
    }
    return '$presentStudents de $totalStudents estudiantes presentes ($formattedPercentage).';
  }
}
