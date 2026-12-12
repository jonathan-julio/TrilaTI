import '../entities/discipline_profile.dart';

abstract interface class DisciplineProfileRepository {
  Future<List<DisciplineProfile>> load();
}
