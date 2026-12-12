import '../../../../core/error/failure.dart';
import '../../domain/entities/pes_area.dart';
import '../../domain/repositories/pes_repository.dart';
import '../datasources/pes_local_datasource.dart';
import '../datasources/pes_remote_datasource.dart';

class PesRepositoryImpl implements PesRepository {
  const PesRepositoryImpl(this._remote, this._local);

  final PesRemoteDataSource _remote;
  final PesLocalDataSource _local;

  @override
  Future<List<PesArea>> getAreas() async {
    try {
      return await _remote.getAreas();
    } catch (_) {
      throw const Failure('Não foi possível carregar as áreas do PES.');
    }
  }

  @override
  Future<List<String>?> getSelectedAreaIds() async =>
      _local.getSelectedAreaIds();

  @override
  Future<void> saveSelectedAreaIds(List<String> ids) =>
      _local.saveSelectedAreaIds(ids);

  String? getSelectedEmphasis() => _local.getSelectedEmphasis();
  Future<void> saveSelectedEmphasis(String id) =>
      _local.saveSelectedEmphasis(id);
}
