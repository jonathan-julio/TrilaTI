import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SemesterSaveBar extends StatelessWidget {
  const SemesterSaveBar({
    super.key,
    required this.scheduledCount,
    required this.scheduledHours,
    required this.isSaving,
    required this.onSave,
  });

  final int scheduledCount;
  final int scheduledHours;
  final bool isSaving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final enabled = scheduledCount > 0 && !isSaving;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$scheduledCount disciplinas',
                    style: const TextStyle(
                      color: AppColors.title,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '$scheduledHours h no semestre',
                    style: const TextStyle(
                      color: AppColors.body,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 68,
              child: FilledButton(
                onPressed: enabled ? onSave : null,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: const Color(0xFFA8B9F7),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('Salvar semestre'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
