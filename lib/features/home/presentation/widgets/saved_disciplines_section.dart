import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';

class SavedDisciplinesSection extends StatelessWidget {
  const SavedDisciplinesSection({
    super.key,
    required this.disciplines,
    required this.selectedCode,
    required this.onAdd,
    required this.onSelect,
    required this.onRemove,
  });

  final List<Discipline> disciplines;
  final String? selectedCode;
  final VoidCallback onAdd;
  final ValueChanged<Discipline> onSelect;
  final ValueChanged<Discipline> onRemove;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Disciplinas salvas',
              style: TextStyle(
                color: AppColors.title,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          TextButton(
            onPressed: onAdd,
            child: const Text(
              '+ Adicionar',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      if (disciplines.isEmpty)
        const _EmptyDisciplines()
      else
        for (final discipline in disciplines)
          _SavedDisciplineTile(
            discipline: discipline,
            selected: discipline.code == selectedCode,
            onSelect: () => onSelect(discipline),
            onRemove: () => onRemove(discipline),
          ),
    ],
  );
}

class _EmptyDisciplines extends StatelessWidget {
  const _EmptyDisciplines();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: AppColors.primary.withValues(alpha: 0.4),
        width: 1.5,
      ),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comece do zero',
          style: TextStyle(
            color: AppColors.title,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Adicione uma disciplina ou atividade para montar sua grade.',
          style: TextStyle(color: AppColors.body, fontSize: 16),
        ),
      ],
    ),
  );
}

class _SavedDisciplineTile extends StatelessWidget {
  const _SavedDisciplineTile({
    required this.discipline,
    required this.selected,
    required this.onSelect,
    required this.onRemove,
  });

  final Discipline discipline;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onSelect,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discipline.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.title,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${discipline.code} · ${discipline.hours}h',
                      style: const TextStyle(
                        color: AppColors.body,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remover disciplina',
                onPressed: onRemove,
                icon: const Icon(Icons.close, color: AppColors.body, size: 20),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
