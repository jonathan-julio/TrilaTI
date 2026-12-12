import '../entities/semester_plan.dart';
import '../repositories/semester_repository.dart';

class SaveSemesterPlan {
  const SaveSemesterPlan(this._repository);

  final SemesterRepository _repository;

  Future<void> call(SemesterPlan plan) => _repository.save(plan);
}
