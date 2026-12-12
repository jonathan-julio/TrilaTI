import '../../domain/entities/discipline_profile.dart';
import '../../domain/repositories/discipline_profile_repository.dart';
import '../discipline_profile_data_source.dart';

class DisciplineProfileRepositoryImpl implements DisciplineProfileRepository {
  const DisciplineProfileRepositoryImpl(this._dataSource);

  final DisciplineProfileDataSource _dataSource;

  @override
  Future<List<DisciplineProfile>> load() => _dataSource.load();
}
