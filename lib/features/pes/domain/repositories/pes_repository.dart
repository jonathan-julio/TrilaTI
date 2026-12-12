import '../entities/pes_area.dart';

abstract class PesRepository {
  Future<List<PesArea>> getAreas();
  Future<List<String>?> getSelectedAreaIds();
  Future<void> saveSelectedAreaIds(List<String> ids);
}
