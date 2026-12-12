import 'package:get/get.dart';

import '../../features/auth/presentation/controllers/login_binding.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/home/presentation/controllers/home_binding.dart';
import '../../features/home/presentation/controllers/home_controller.dart';
import '../../features/pes/presentation/controllers/setup_binding.dart';
import '../../features/pes/presentation/pages/setup_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/semester_page.dart';
import '../../features/home/domain/usecases/get_semester_plan.dart';
import '../../features/home/domain/usecases/save_semester_plan.dart';
import '../../features/curriculum/presentation/controllers/discipline_binding.dart';
import '../../features/curriculum/presentation/pages/discipline_page.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.setup,
      page: () => const SetupPage(),
      binding: SetupBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.discipline,
      page: () => const DisciplinePage(),
      binding: DisciplineBinding(),
    ),
    GetPage(
      name: AppRoutes.semester,
      page: () => SemesterPage(
        controller: Get.find<HomeController>(),
        getPlan: Get.find<GetSemesterPlan>(),
        savePlan: Get.find<SaveSemesterPlan>(),
      ),
    ),
  ];
}
