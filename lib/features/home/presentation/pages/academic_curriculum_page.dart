import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../controllers/home_controller.dart';
import '../widgets/academic_course_card.dart';

class AcademicCurriculumPage extends StatelessWidget {
  const AcademicCurriculumPage({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      title: const Text('Currículo acadêmico'),
    ),
    body: Obx(() {
      final emphasis = controller.emphasis.value;
      final statuses = controller.academicStatuses;
      final error = controller.progressError.value;
      final saving = controller.isSavingProgress.value;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            emphasis.name,
            style: const TextStyle(
              color: AppColors.title,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Informe a situação de cada disciplina. Somente as concluídas contam no progresso.',
            style: TextStyle(color: AppColors.body),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vagas genéricas de optativas não são contabilizadas.',
            style: TextStyle(color: AppColors.body),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error, style: const TextStyle(color: Colors.red)),
            TextButton(
              onPressed: controller.loadAcademicProgress,
              child: const Text('Tentar novamente'),
            ),
          ],
          for (var index = 0; index < emphasis.semesters.length; index++) ...[
            const SizedBox(height: 20),
            Text(
              '${index + 1}º período',
              style: const TextStyle(
                color: AppColors.title,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (final name in emphasis.semesters[index])
              AcademicCourseCard(
                name: name,
                status: statuses[name],
                enabled: !saving && error == null,
                isGeneric: !isNamedCurriculumCourse(name),
                dropdownKey: ValueKey('academic-status-$name'),
                onChanged: (status) => controller.updateAcademicStatus(name, status),
              ),
          ],
        ],
      );
    }),
  );
}
