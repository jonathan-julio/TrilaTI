import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class CourseStatus extends StatelessWidget {
  const CourseStatus({
    super.key,
    required this.done,
    required this.current,
    required this.number,
  });

  final bool done;
  final bool current;
  final int number;

  @override
  Widget build(BuildContext context) {
    if (current) {
      return Container(
        width: 74,
        height: 74,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Color(0xFFAAE9DF),
          shape: BoxShape.circle,
        ),
        child: Container(
          width: 58,
          height: 58,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF2FC5A5),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x332144C8),
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: const Text(
            '•••',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? AppColors.primary : const Color(0xFFF3F6FF),
        shape: BoxShape.circle,
        border: done
            ? null
            : Border.all(color: const Color(0xFFAABBDD), width: 2),
        boxShadow: done
            ? const [
                BoxShadow(
                  color: Color(0x332144C8),
                  offset: Offset(0, 4),
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: done
          ? const Icon(Icons.check, size: 20, color: Colors.white)
          : Text(
              '$number',
              style: const TextStyle(
                color: AppColors.body,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
