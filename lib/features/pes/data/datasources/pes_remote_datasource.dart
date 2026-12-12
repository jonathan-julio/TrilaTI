import '../models/pes_area_model.dart';

abstract class PesRemoteDataSource {
  Future<List<PesAreaModel>> getAreas();
}
