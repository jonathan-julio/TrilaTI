import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/home_controller.dart';
import '../pages/catalog_page.dart';
import '../pages/category_page.dart';
import 'area_grid.dart';
import 'catalog_button.dart';
import 'professor_row.dart';

class CurriculumTab extends StatelessWidget {
  const CurriculumTab({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
    children: [
      Obx(
        () => controller.isLoadingCatalog.value
            ? const LinearProgressIndicator()
            : controller.catalogError.value != null
            ? Text(
                controller.catalogError.value!,
                style: const TextStyle(color: Colors.red),
              )
            : _CatalogContent(controller: controller),
      ),
    ],
  );
}

class _CatalogContent extends StatelessWidget {
  const _CatalogContent({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final catalog = controller.catalog.value!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explorar por área',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.title,
          ),
        ),
        const SizedBox(height: 12),
        AreaGrid(
          categories: catalog.categories,
          onCategorySelected: (category) {
            Get.to(
              () => CategoryPage(
                category: category,
                disciplines: controller.disciplinesByCategory(category.id),
                controller: controller,
              ),
            );
          },
        ),
        const SizedBox(height: 17),
        const Text(
          'Professores',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.title,
          ),
        ),
        const SizedBox(height: 11),
        ProfessorRow(professors: catalog.professors),
        const SizedBox(height: 17),
        CatalogButton(
          disciplineCount: catalog.disciplines.length,
          professorCount: catalog.professors.length,
          onTap: () {
            Get.to(
              () => CatalogPage(
                disciplines: catalog.disciplines,
                controller: controller,
              ),
            );
          },
        ),
      ],
    );
  }
}
