import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../controllers/home_controller.dart';
import '../widgets/app_placeholder.dart';
import '../widgets/curriculum_tab.dart';
import '../widgets/home_content.dart';
import '../widgets/home_navigation_bar.dart';
import '../widgets/panel_tab.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Obx(
        () {
          final progress = AcademicProgress(
            controller.emphasis.value,
            Map<String, AcademicStatus>.of(controller.academicStatuses),
          );
          return IndexedStack(
          index: controller.currentTab.value,
          children: [
            HomeContent(
              emphasis: controller.emphasis.value,
              progress: progress,
              progressError: controller.progressError.value,
              onDisciplineTap: (name) => controller.openDiscipline(
                controller.disciplineForCourse(name),
              ),
            ),
            CurriculumTab(controller: controller),
            const AppPlaceholder(
              title: 'Comunidade',
              icon: Icons.chat_bubble_outline,
            ),
            PanelTab(
              controller: controller,
              progress: progress,
              progressError: controller.progressError.value,
            ),
          ],
          );
        },
      ),
    ),
    bottomNavigationBar: Obx(
      () => HomeNavigationBar(
        selectedIndex: controller.currentTab.value,
        onDestinationSelected: controller.selectTab,
      ),
    ),
  );
}
