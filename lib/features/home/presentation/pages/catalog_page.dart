import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';
import '../controllers/home_controller.dart';
import 'category_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({
    super.key,
    required this.disciplines,
    required this.controller,
  });

  final List<Discipline> disciplines;
  final HomeController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.title),
        onPressed: Get.back,
      ),
      title: const Text(
        'Catálogo completo',
        style: TextStyle(
          color: AppColors.title,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${disciplines.length} disciplinas',
              style: const TextStyle(
                color: AppColors.title,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: Get.back,
              child: const Text(
                'Limpar filtros',
                style: TextStyle(fontSize: 10, color: AppColors.primary),
              ),
            ),
          ],
        ),
        for (final discipline in disciplines) _disciplineCard(discipline),
      ],
    ),
  );

  Widget _disciplineCard(Discipline discipline) {
    final category = controller.categoryById(discipline.categoryId);
    if (category == null) {
      return const SizedBox.shrink();
    }

    return CatalogDisciplineCard(
      discipline: discipline,
      professor: controller.professorFor(discipline),
      category: category,
      onTap: () => controller.openDiscipline(discipline),
    );
  }
}
