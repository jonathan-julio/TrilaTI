import '../../domain/entities/semester_plan.dart';
import '../../domain/repositories/semester_repository.dart';
import '../datasources/semester_local_datasource.dart';

class SemesterRepositoryImpl implements SemesterRepository {
  const SemesterRepositoryImpl(this._dataSource);

  final SemesterLocalDataSource _dataSource;

  @override
  SemesterPlan load() => _dataSource.load();

  @override
  Future<void> save(SemesterPlan plan) => _dataSource.save(plan);
}
