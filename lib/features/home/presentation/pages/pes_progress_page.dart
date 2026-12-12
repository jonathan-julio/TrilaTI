import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../../../pes/domain/entities/pes_area.dart';
import '../../../pes/domain/usecases/get_pes_areas.dart';
import '../controllers/home_controller.dart';
import 'pes_detail_page.dart';

class PesProgressPage extends StatefulWidget {
  const PesProgressPage({
    super.key,
    required this.controller,
    required this.getAreas,
  });

  final HomeController controller;
  final GetPesAreas getAreas;

  @override
  State<PesProgressPage> createState() => _PesProgressPageState();
}

class _PesProgressPageState extends State<PesProgressPage> {
  late Future<List<PesArea>> areas = widget.getAreas();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.background,
      title: const Text('Progresso nos PES'),
    ),
    body: FutureBuilder<List<PesArea>>(
      future: areas,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _ErrorState(
            message: 'Não foi possível carregar os PES: ${snapshot.error}',
            onRetry: () => setState(() => areas = widget.getAreas()),
          );
        }
        final items = snapshot.requireData;
        if (items.isEmpty) {
          return const Center(child: Text('Nenhum PES disponível.'));
        }
        return Obx(() {
          final statuses = Map<String, AcademicStatus>.of(
            widget.controller.academicStatuses,
          );
          return _ProgressContent(
            areas: items,
            statuses: statuses,
            controller: widget.controller,
          );
        });
      },
    ),
  );
}

class _ProgressContent extends StatelessWidget {
  const _ProgressContent({
    required this.areas,
    required this.statuses,
    required this.controller,
  });

  final List<PesArea> areas;
  final Map<String, AcademicStatus> statuses;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final progress = [
      for (final area in areas)
        _AreaProgress(
          area: area,
          statusFor: (discipline) =>
              statuses[controller.pesStatusKey(discipline)],
        ),
    ];
    final completed = progress.where((item) => item.isCompleted).length;
    final inProgress = progress.where((item) => item.isInProgress).length;
    final possible = progress.length - completed - inProgress;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            _SummaryCard(
              value: '$completed',
              label: 'concluídos',
              background: Colors.white,
              foreground: AppColors.title,
            ),
            const SizedBox(width: 10),
            _SummaryCard(
              value: '$inProgress',
              label: 'em andamento',
              background: AppColors.primary,
              foreground: Colors.white,
            ),
            const SizedBox(width: 10),
            _SummaryCard(
              value: '$possible',
              label: 'Possíveis',
              background: const Color(0xFF59C3A6),
              foreground: AppColors.title,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Campos do saber',
                style: TextStyle(
                  color: AppColors.title,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${areas.length} campos',
              style: const TextStyle(
                color: AppColors.body,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (var index = 0; index < progress.length; index++)
          _AreaProgressCard(
            progress: progress[index],
            index: index,
            onTap: () => Get.to(
              () => PesDetailPage(
                area: progress[index].area,
                controller: controller,
              ),
            ),
          ),
      ],
    );
  }
}

class _AreaProgress {
  _AreaProgress({required this.area, required this.statusFor})
    : trackedHours = area.disciplines.fold(
        0,
        (total, discipline) =>
            total + (statusFor(discipline) == null ? 0 : discipline.hours),
      ),
      completedHours = area.disciplines.fold(
        0,
        (total, discipline) =>
            total +
            (statusFor(discipline) == AcademicStatus.completed
                ? discipline.hours
                : 0),
      );

  final PesArea area;
  final AcademicStatus? Function(PesDiscipline discipline) statusFor;
  final int trackedHours;
  final int completedHours;

  double get fraction =>
      area.minHours == 0 ? 0 : (trackedHours / area.minHours).clamp(0, 1);
  int get percentage => (fraction * 100).round();
  String get percentageLabel {
    final value = fraction * 100;
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1).replaceAll('.', ',');
    return '$formatted%';
  }

  bool get isCompleted => completedHours >= area.minHours;
  bool get isInProgress => trackedHours > 0 && !isCompleted;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String value;
  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      height: 100,
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: foreground,
              fontSize: 34,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AreaProgressCard extends StatelessWidget {
  const _AreaProgressCard({
    required this.progress,
    required this.index,
    required this.onTap,
  });

  final _AreaProgress progress;
  final int index;
  final VoidCallback onTap;

  static const _colors = [
    (Color(0xFFE5EBFF), AppColors.primary),
    (Color(0xFFF9E5EC), Color(0xFFC63860)),
    (Color(0xFFECE8FF), Color(0xFF7254FF)),
    (Color(0xFFE1F2EC), Color(0xFF388A70)),
    (Color(0xFFFBEADE), Color(0xFFC35C25)),
    (Color(0xFFF0E3F8), Color(0xFF8A3DBA)),
    (Color(0xFFE7EEFF), Color(0xFF4263C5)),
  ];

  @override
  Widget build(BuildContext context) {
    final (background, color) = _colors[index % _colors.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    Icons.workspace_premium_outlined,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.area.name,
                        style: const TextStyle(
                          color: AppColors.title,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: progress.fraction,
                                minHeight: 8,
                                backgroundColor: AppColors.background,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            progress.percentageLabel,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${progress.trackedHours}h de ${progress.area.minHours}h',
                            style: const TextStyle(
                              color: AppColors.body,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (progress.isInProgress)
                            const _GoalBadge(label: 'Meta'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalBadge extends StatelessWidget {
  const _GoalBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0D1),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF95621D),
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Tentar novamente')),
        ],
      ),
    ),
  );
}
