import 'package:get/get.dart';

import 'home_controller.dart';
import '../../../curriculum/data/catalog_data_source.dart';
import '../../../curriculum/data/repositories/academic_progress_repository_impl.dart';
import '../../../curriculum/data/repositories/catalog_repository_impl.dart';
import '../../../pes/domain/usecases/save_selected_pes_areas.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => HomeController(
      CatalogRepositoryImpl(CatalogDataSource()),
      AcademicProgressRepositoryImpl(Get.find<SharedPreferences>()),
      Get.find<SaveSelectedPesAreas>(),
      Get.find<SharedPreferences>(),
    ),
  );
}
