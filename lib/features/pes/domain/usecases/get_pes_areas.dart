import '../entities/pes_area.dart';
import '../repositories/pes_repository.dart';

class GetPesAreas {
  const GetPesAreas(this._repository);

  final PesRepository _repository;

  Future<List<PesArea>> call() => _repository.getAreas();
}
