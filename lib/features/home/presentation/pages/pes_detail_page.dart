import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../../../pes/domain/entities/pes_area.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_navigation_bar.dart';

class PesDetailPage extends StatelessWidget {
  const PesDetailPage({
    super.key,
    required this.area,
    required this.controller,
  });

  final PesArea area;
  final HomeController controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      title: const Text('Campo'),
    ),
    body: Obx(() {
      final statuses = Map<String, AcademicStatus>.of(
        controller.academicStatuses,
      );
      final completed = area.disciplines
          .where(
            (discipline) =>
                statuses[controller.pesStatusKey(discipline)] ==
                AcademicStatus.completed,
          )
          .toList();
      final requiredPending = area.disciplines
          .where(
            (discipline) =>
                discipline.type == 'OBRIGATORIA' &&
                statuses[controller.pesStatusKey(discipline)] !=
                    AcademicStatus.completed,
          )
          .toList();
      final electives = area.disciplines
          .where(
            (discipline) =>
                discipline.type != 'OBRIGATORIA' &&
                statuses[controller.pesStatusKey(discipline)] !=
                    AcademicStatus.completed,
          )
          .toList();
      final trackedHours = area.disciplines.fold(
        0,
        (total, discipline) =>
            total +
            (statuses[controller.pesStatusKey(discipline)] == null
                ? 0
                : discipline.hours),
      );
      final fraction = area.minHours == 0
          ? 0.0
          : (trackedHours / area.minHours).clamp(0, 1).toDouble();
      final percentage = fraction == fraction.roundToDouble()
          ? fraction.toStringAsFixed(0)
          : fraction.toStringAsFixed(1).replaceAll('.', ',');

      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _FieldHeader(
            area: area,
            trackedHours: trackedHours,
            fraction: fraction,
            percentage: '$percentage%',
          ),
          const SizedBox(height: 22),
          _SectionTitle(title: 'Concluídas', count: completed.length),
          const SizedBox(height: 8),
          for (final discipline in completed)
            _DisciplineTile(
              discipline: discipline,
              status: AcademicStatus.completed,
              color: AppColors.primary,
            ),
          if (completed.isEmpty)
            const _EmptySection(message: 'Nenhuma disciplina concluída ainda.'),
          const SizedBox(height: 18),
          _SectionTitle(
            title: 'Obrigatórias pendentes',
            count: requiredPending.length,
          ),
          const SizedBox(height: 8),
          for (final discipline in requiredPending)
            _DisciplineTile(
              discipline: discipline,
              status: statuses[controller.pesStatusKey(discipline)],
              color: const Color(0xFF7054F6),
            ),
          const SizedBox(height: 18),
          _SectionTitle(title: 'Optativas', count: electives.length),
          const SizedBox(height: 8),
          for (final discipline in electives)
            _DisciplineTile(
              discipline: discipline,
              status: statuses[controller.pesStatusKey(discipline)],
              color: const Color(0xFFD25B25),
            ),
        ],
      );
    }),
    bottomNavigationBar: HomeNavigationBar(
      selectedIndex: 3,
      onDestinationSelected: (index) {
        Get.until((route) => route.isFirst);
        controller.selectTab(index);
      },
    ),
  );
}

class _FieldHeader extends StatelessWidget {
  const _FieldHeader({
    required this.area,
    required this.trackedHours,
    required this.fraction,
    required this.percentage,
  });

  final PesArea area;
  final int trackedHours;
  final double fraction;
  final String percentage;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Icon(
                Icons.workspace_premium_outlined,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    area.name,
                    style: const TextStyle(
                      color: AppColors.title,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'PES/IMD • ${area.minHours}h mínimas',
                    style: const TextStyle(
                      color: AppColors.body,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                '${trackedHours}h de ${area.minHours}h registradas',
                style: const TextStyle(
                  color: AppColors.title,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              percentage,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 9,
            backgroundColor: AppColors.background,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _InfoBadge(
              label: 'Faltam ${area.minHours - trackedHours}h',
              background: AppColors.background,
              foreground: AppColors.body,
            ),
            const SizedBox(width: 10),
            const _InfoBadge(
              label: 'Meta do campo',
              background: Color(0xFFFFF0D1),
              foreground: Color(0xFF95621D),
            ),
          ],
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        title,
        style: const TextStyle(
          color: AppColors.title,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(width: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE7FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            color: Color(0xFF7054F6),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}

class _DisciplineTile extends StatelessWidget {
  const _DisciplineTile({
    required this.discipline,
    required this.status,
    required this.color,
  });

  final PesDiscipline discipline;
  final AcademicStatus? status;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: status == AcademicStatus.completed
                ? AppColors.primary
                : Colors.transparent,
            shape: BoxShape.circle,
            border: status == AcademicStatus.completed
                ? null
                : Border.all(color: color, width: 2),
          ),
          child: status == AcademicStatus.completed
              ? const Icon(Icons.check, color: Colors.white, size: 19)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                discipline.name,
                style: const TextStyle(
                  color: AppColors.title,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${discipline.code} • ${discipline.hours}H'
                '${status == AcademicStatus.enrolled ? ' • MATRICULADA' : ''}',
                style: const TextStyle(
                  color: AppColors.body,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: foreground,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(message, style: const TextStyle(color: AppColors.body)),
  );
}
