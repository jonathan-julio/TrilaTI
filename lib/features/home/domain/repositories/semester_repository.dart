import '../entities/semester_plan.dart';

abstract interface class SemesterRepository {
  SemesterPlan load();
  Future<void> save(SemesterPlan plan);
}
