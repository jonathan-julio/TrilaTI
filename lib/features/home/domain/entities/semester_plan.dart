class SemesterPlan {
  SemesterPlan({
    required List<String> savedDisciplineCodes,
    required List<List<String>> scheduleCodesByShift,
    required this.shift,
    required this.selectedDisciplineCode,
  }) : savedDisciplineCodes = List.unmodifiable(savedDisciplineCodes),
       scheduleCodesByShift = List.unmodifiable([
         for (final schedule in scheduleCodesByShift)
           List.unmodifiable(schedule),
       ]);

  final List<String> savedDisciplineCodes;
  final List<List<String>> scheduleCodesByShift;
  final int shift;
  final String? selectedDisciplineCode;
}
