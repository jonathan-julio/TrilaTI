import '../entities/academic_progress.dart';

abstract interface class AcademicProgressRepository {
  Map<String, AcademicStatus> load();
  Future<void> save(Map<String, AcademicStatus> statuses);
}
