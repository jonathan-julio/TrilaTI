import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_fake_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_with_sigaa.dart';
import '../../features/pes/data/datasources/pes_fake_datasource.dart';
import '../../features/pes/data/datasources/pes_local_datasource.dart';
import '../../features/pes/data/repositories/pes_repository_impl.dart';
import '../../features/pes/domain/repositories/pes_repository.dart';
import '../../features/pes/domain/usecases/get_pes_areas.dart';
import '../../features/pes/domain/usecases/has_completed_setup.dart';
import '../../features/pes/domain/usecases/save_selected_pes_areas.dart';
import '../../features/home/data/datasources/semester_local_datasource.dart';
import '../../features/home/data/repositories/semester_repository_impl.dart';
import '../../features/home/domain/repositories/semester_repository.dart';
import '../../features/home/domain/usecases/get_semester_plan.dart';
import '../../features/home/domain/usecases/save_semester_plan.dart';

/// Dependências compartilhadas entre features, vivas durante todo o app.
class AppBinding extends Bindings {
  AppBinding(this._prefs);

  final SharedPreferences _prefs;

  @override
  void dependencies() {
    Get.put<SharedPreferences>(_prefs, permanent: true);
    Get.put<SemesterRepository>(
      SemesterRepositoryImpl(SemesterLocalDataSource(_prefs)),
      permanent: true,
    );
    Get.put(GetSemesterPlan(Get.find<SemesterRepository>()), permanent: true);
    Get.put(SaveSemesterPlan(Get.find<SemesterRepository>()), permanent: true);
    Get.put<AuthRepository>(
      AuthRepositoryImpl(AuthFakeDataSource()),
      permanent: true,
    );
    Get.put<PesRepository>(
      PesRepositoryImpl(PesFakeDataSource(), PesLocalDataSource(_prefs)),
      permanent: true,
    );
    Get.put(LoginWithSigaa(Get.find()), permanent: true);
    Get.put(HasCompletedSetup(Get.find()), permanent: true);
    Get.put(GetPesAreas(Get.find()), permanent: true);
    Get.put(SaveSelectedPesAreas(Get.find()), permanent: true);
  }
}
