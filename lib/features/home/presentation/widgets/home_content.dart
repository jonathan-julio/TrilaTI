import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/emphasis.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import 'period_card.dart';
import 'progress_card.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({
    super.key,
    required this.emphasis,
    required this.progress,
    required this.progressError,
    required this.onDisciplineTap,
  });

  final Emphasis emphasis;
  final AcademicProgress progress;
  final String? progressError;
  final ValueChanged<String> onDisciplineTap;

  @override
  Widget build(BuildContext context) {
    final periods = emphasis.semesters.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
      children: [
        ProgressCard(progress: progress, error: progressError),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'ÊNFASE EM ${emphasis.name.toUpperCase()}',
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: AppColors.body,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Sua trilha',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.title,
                ),
              ),
              Text(
                '$periods períodos',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.body,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < periods; i++)
          PeriodCard(
            emphasis: emphasis,
            progress: progress,
            progressError: progressError,
            index: i,
            onDisciplineTap: onDisciplineTap,
          ),
      ],
    );
  }
}
