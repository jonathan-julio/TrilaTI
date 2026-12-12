import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';

class AcademicCourseCard extends StatelessWidget {
  const AcademicCourseCard({
    super.key,
    required this.name,
    required this.status,
    required this.enabled,
    required this.onChanged,
    this.details,
    this.isGeneric = false,
    this.dropdownKey,
  });

  final String name;
  final AcademicStatus? status;
  final bool enabled;
  final Future<void> Function(AcademicStatus?) onChanged;
  final String? details;
  final bool isGeneric;
  final Key? dropdownKey;

  Future<void> _update(BuildContext context, String value) async {
    final AcademicStatus? choice = switch (value) {
      'pending' => null,
      'enrolled' => AcademicStatus.enrolled,
      'completed' => AcademicStatus.completed,
      _ => throw ArgumentError.value(value, 'value', 'Situação inválida'),
    };
    try {
      await onChanged(choice);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar a disciplina: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(
            color: AppColors.title,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (details != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              details!,
              style: const TextStyle(color: AppColors.body, fontSize: 12),
            ),
          ),
        if (isGeneric)
          const Padding(
            padding: EdgeInsets.only(top: 6, bottom: 4),
            child: Text(
              'Vaga genérica • não contabilizada',
              style: TextStyle(color: AppColors.body, fontSize: 12),
            ),
          )
        else
          DropdownButton<String>(
            key: dropdownKey,
            value: status?.name ?? 'pending',
            isExpanded: true,
            underline: const SizedBox.shrink(),
            onChanged: enabled
                ? (value) {
                    if (value != null) _update(context, value);
                  }
                : null,
            items: const [
              DropdownMenuItem(value: 'pending', child: Text('Não cursada')),
              DropdownMenuItem(value: 'enrolled', child: Text('Matriculada')),
              DropdownMenuItem(value: 'completed', child: Text('Concluída')),
            ],
          ),
      ],
    ),
  );
}
