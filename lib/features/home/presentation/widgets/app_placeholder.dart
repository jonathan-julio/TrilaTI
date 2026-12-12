import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class AppPlaceholder extends StatelessWidget {
  const AppPlaceholder({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 52, color: AppColors.primary),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.title,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Em breve no TrilhaTI',
          style: TextStyle(color: AppColors.body),
        ),
      ],
    ),
  );
}
