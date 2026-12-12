import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SemesterHeader extends StatelessWidget {
  const SemesterHeader({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onBack,
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(Icons.arrow_back, color: AppColors.title, size: 25),
          ),
        ),
      ),
      const SizedBox(width: 16),
      const Expanded(
        child: Text(
          'Montar meu semestre',
          style: TextStyle(
            color: AppColors.title,
            fontSize: 25,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}
