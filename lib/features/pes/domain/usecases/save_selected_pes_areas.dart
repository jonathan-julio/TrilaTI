import '../repositories/pes_repository.dart';

class SaveSelectedPesAreas {
  const SaveSelectedPesAreas(this._repository);

  final PesRepository _repository;

  Future<void> call(List<String> ids) {
    if (ids.isEmpty) {
      throw ArgumentError('Selecione ao menos uma área.');
    }
    return _repository.saveSelectedAreaIds(ids);
  }
}
