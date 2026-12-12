import 'package:get/get.dart';

import '../../data/catalog_data_source.dart';
import '../../data/discipline_profile_data_source.dart';
import '../../data/repositories/catalog_repository_impl.dart';
import '../../data/repositories/discipline_profile_repository_impl.dart';
import 'discipline_controller.dart';

class DisciplineBinding extends Bindings {
  @override
  void dependencies() {
    final arguments = Get.arguments;
    if (arguments is! DisciplineDetailsArguments) {
      throw ArgumentError.value(
        arguments,
        'arguments',
        'Os dados da disciplina são obrigatórios para abrir a tela.',
      );
    }

    Get.lazyPut(
      () => DisciplineController(
        discipline: arguments.discipline,
        professor: arguments.professor,
        category: arguments.category,
        catalogRepository: CatalogRepositoryImpl(CatalogDataSource()),
        profileRepository: DisciplineProfileRepositoryImpl(
          DisciplineProfileDataSource(),
        ),
      ),
    );
  }
}
