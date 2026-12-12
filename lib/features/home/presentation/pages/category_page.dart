import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';
import '../controllers/home_controller.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({
    super.key,
    required this.category,
    required this.disciplines,
    required this.controller,
  });

  final CatalogCategory category;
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
      title: Text(
        category.name,
        style: const TextStyle(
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
        for (final discipline in disciplines)
          CatalogDisciplineCard(
            discipline: discipline,
            professor: controller.professorFor(discipline),
            category: category,
            onTap: () => controller.openDiscipline(discipline),
          ),
      ],
    ),
  );
}

class CatalogDisciplineCard extends StatelessWidget {
  const CatalogDisciplineCard({
    super.key,
    required this.discipline,
    required this.professor,
    required this.category,
    required this.onTap,
  });

  final Discipline discipline;
  final String professor;
  final CatalogCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: category.color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(category.icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  discipline.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.title,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${discipline.code} · $professor',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.body, fontSize: 9),
                ),
                const SizedBox(height: 2),
                Text(
                  category.name,
                  style: TextStyle(
                    color: category.color,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: category.color, size: 17),
        ],
      ),
    ),
  );
}
