import '../repositories/pes_repository.dart';

class HasCompletedSetup {
  const HasCompletedSetup(this._repository);

  final PesRepository _repository;

  Future<bool> call() async {
    final ids = await _repository.getSelectedAreaIds();
    return ids != null && ids.isNotEmpty;
  }
}
