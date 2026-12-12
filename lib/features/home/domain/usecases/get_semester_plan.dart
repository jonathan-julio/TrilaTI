import '../entities/semester_plan.dart';
import '../repositories/semester_repository.dart';

class GetSemesterPlan {
  const GetSemesterPlan(this._repository);

  final SemesterRepository _repository;

  SemesterPlan call() => _repository.load();
}
