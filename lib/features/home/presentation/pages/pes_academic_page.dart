import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../../../pes/domain/entities/pes_area.dart';
import '../../../pes/domain/usecases/get_pes_areas.dart';
import '../controllers/home_controller.dart';
import '../widgets/academic_course_card.dart';

class PesAcademicPage extends StatefulWidget {
  const PesAcademicPage({
    super.key,
    required this.controller,
    required this.getAreas,
  });

  final HomeController controller;
  final GetPesAreas getAreas;

  @override
  State<PesAcademicPage> createState() => _PesAcademicPageState();
}

class _PesAcademicPageState extends State<PesAcademicPage> {
  late Future<List<PesArea>> areas = widget.getAreas();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      title: const Text('Currículo dos PES'),
    ),
    body: FutureBuilder<List<PesArea>>(
      future: areas,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Não foi possível carregar os PES: ${snapshot.error}'),
                TextButton(
                  onPressed: () => setState(() => areas = widget.getAreas()),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }
        final items = snapshot.requireData;
        if (items.isEmpty) {
          return const Center(child: Text('Nenhum PES disponível.'));
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Escolha um PES para informar suas disciplinas matriculadas ou concluídas.',
              style: TextStyle(color: AppColors.body),
            ),
            const SizedBox(height: 16),
            for (final area in items)
              Card(
                color: Colors.white,
                child: ListTile(
                  title: Text(area.name),
                  subtitle: Text('${area.disciplines.length} disciplinas'),
                  trailing: const Icon(Icons.arrow_forward, color: AppColors.primary),
                  onTap: () => Get.to(
                    () => _PesCoursesPage(area: area, controller: widget.controller),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _PesCoursesPage extends StatelessWidget {
  const _PesCoursesPage({required this.area, required this.controller});

  final PesArea area;
  final HomeController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      title: Text(area.name),
    ),
    body: Obx(() {
      final statuses = Map<String, AcademicStatus>.of(controller.academicStatuses);
      final error = controller.progressError.value;
      final saving = controller.isSavingProgress.value;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const Text(
            'Informe a situação de cada disciplina deste PES.',
            style: TextStyle(color: AppColors.body),
          ),
          const SizedBox(height: 12),
          if (error != null) ...[
            Text(error, style: const TextStyle(color: Colors.red)),
            TextButton(
              onPressed: controller.loadAcademicProgress,
              child: const Text('Tentar novamente'),
            ),
          ],
          if (area.disciplines.isEmpty)
            const Text('Nenhuma disciplina disponível para este PES.'),
          for (final discipline in area.disciplines)
            AcademicCourseCard(
              name: discipline.name,
              details: '${discipline.code} • ${discipline.hours}h • ${_typeLabel(discipline.type)}',
              status: statuses[controller.pesStatusKey(discipline)],
              enabled: !saving && error == null,
              dropdownKey: ValueKey('pes-status-${discipline.code}'),
              onChanged: (status) => controller.updatePesStatus(discipline, status),
            ),
        ],
      );
    }),
  );

  String _typeLabel(String type) => switch (type) {
    'OBRIGATORIA' => 'Obrigatória',
    'OPTATIVA' => 'Optativa',
    _ => type,
  };
}
