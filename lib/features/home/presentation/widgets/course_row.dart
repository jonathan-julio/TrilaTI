import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../utils/course_metadata.dart';
import 'course_status.dart';

class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.name,
    required this.done,
    required this.current,
    required this.showStatus,
    required this.number,
    required this.onTap,
  });

  final String name;
  final bool done;
  final bool current;
  final bool showStatus;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      child: SizedBox(
        height: current ? 74 : 62,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: current ? 0 : 7,
              width: current ? 169 : 185,
              child: Container(
                padding: current
                    ? const EdgeInsets.symmetric(horizontal: 8, vertical: 7)
                    : EdgeInsets.zero,
                decoration: current
                    ? BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: const Color(0xFF2FC5A5)),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${courseCode(name)} • ${courseHours(name)}',
                      style: TextStyle(
                        fontSize: 10,
                        color: current
                            ? const Color(0xFF168D79)
                            : AppColors.body,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.title,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (showStatus) Positioned(
              top: current ? 0 : 7,
              right: current ? 65 : (number.isOdd ? 54 : 81),
              child: CourseStatus(done: done, current: current, number: number),
            ),
          ],
        ),
      ),
    ),
  );
}
