import '../../domain/entities/catalog.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../catalog_data_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._dataSource);

  final CatalogDataSource _dataSource;

  @override
  Future<Catalog> load() => _dataSource.load();
}
