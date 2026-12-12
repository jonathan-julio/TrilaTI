class SemesterPlan {
  SemesterPlan({
    required List<String> savedDisciplineCodes,
    required List<List<String>> scheduleCodesByShift,
    required this.shift,
    required this.selectedDisciplineCode,
  }) : savedDisciplineCodes = List.unmodifiable(
         savedDisciplineCodes.whereType<String>(),
       ),
       scheduleCodesByShift = List.unmodifiable(<List<String>>[
         for (final schedule in scheduleCodesByShift)
           List.unmodifiable(schedule.whereType<String>()),
       ]);

  final List<String> savedDisciplineCodes;
  final List<List<String>> scheduleCodesByShift;
  final int shift;
  final String? selectedDisciplineCode;
}
