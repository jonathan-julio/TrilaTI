import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../../../curriculum/domain/entities/emphasis.dart';
import 'course_row.dart';

class PeriodCard extends StatelessWidget {
  const PeriodCard({
    super.key,
    required this.emphasis,
    required this.progress,
    required this.progressError,
    required this.index,
    required this.onDisciplineTap,
  });

  final Emphasis emphasis;
  final AcademicProgress progress;
  final String? progressError;
  final int index;
  final ValueChanged<String> onDisciplineTap;

  @override
  Widget build(BuildContext context) {
    final courses = emphasis.semesters[index];
    final namedCourses = courses.where(isNamedCurriculumCourse).toSet();
    final completed = namedCourses.where(
      (name) => progress.statusFor(name) == AcademicStatus.completed,
    ).length;
    final enrolled = namedCourses.where(
      (name) => progress.statusFor(name) == AcademicStatus.enrolled,
    ).length;
    final isDark = completed > 0 || enrolled > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 11),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF4036D0) : const Color(0xFFD9E3FF),
            borderRadius: BorderRadius.circular(17),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}º Período',
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.title,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      progressError != null
                          ? 'Situação indisponível'
                          : '$enrolled matriculadas',
                      style: TextStyle(color: isDark ? Colors.white70 : AppColors.body, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (progressError == null)
                Text(
                  '$completed de ${namedCourses.length}',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.title,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (var courseIndex = 0; courseIndex < courses.length; courseIndex++)
          CourseRow(
            name: courses[courseIndex],
            done: progress.statusFor(courses[courseIndex]) == AcademicStatus.completed,
            current: progress.statusFor(courses[courseIndex]) == AcademicStatus.enrolled,
            showStatus: progressError == null && isNamedCurriculumCourse(courses[courseIndex]),
            number: courseIndex + 1,
            onTap: () => onDisciplineTap(courses[courseIndex]),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}
