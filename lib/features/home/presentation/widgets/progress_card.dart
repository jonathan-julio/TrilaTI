import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.progress, required this.error});

  final AcademicProgress progress;
  final String? error;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ÊNFASE',
          style: TextStyle(
            fontSize: 9,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            color: AppColors.body,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                progress.emphasis.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.title,
                ),
              ),
            ),
            if (error == null)
              Text(
                '${progress.percentage}%',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (error == null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.fraction,
              minHeight: 9,
              backgroundColor: const Color(0xFFE6ECFA),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${progress.completed} de ${progress.total} disciplinas concluídas • '
            '${progress.enrolled} matriculadas',
            style: const TextStyle(color: AppColors.body, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          const Text(
            'Vagas genéricas de optativas não são contabilizadas.',
            style: TextStyle(color: AppColors.body, fontSize: 11),
          ),
        ] else
          Text(error!, style: const TextStyle(color: Colors.red)),
      ],
    ),
  );
}
