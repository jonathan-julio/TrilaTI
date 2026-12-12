import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';

class DisciplinePickerSheet extends StatelessWidget {
  const DisciplinePickerSheet({
    super.key,
    required this.disciplines,
    required this.savedCodes,
    required this.onSelected,
  });

  final List<Discipline> disciplines;
  final Set<String> savedCodes;
  final ValueChanged<Discipline> onSelected;

  static Future<void> show({
    required BuildContext context,
    required List<Discipline> disciplines,
    required Set<String> savedCodes,
    required ValueChanged<Discipline> onSelected,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    builder: (_) => DisciplinePickerSheet(
      disciplines: disciplines,
      savedCodes: savedCodes,
      onSelected: onSelected,
    ),
  );

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.78,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Adicionar disciplina',
                    style: TextStyle(
                      color: AppColors.title,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: Navigator.of(context).pop,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              itemCount: disciplines.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final discipline = disciplines[index];
                final alreadyAdded = savedCodes.contains(discipline.code);
                return ListTile(
                  enabled: !alreadyAdded,
                  tileColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(
                    discipline.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text('${discipline.code} · ${discipline.hours}h'),
                  trailing: Icon(
                    alreadyAdded ? Icons.check : Icons.add,
                    color: alreadyAdded
                        ? const Color(0xFF388A70)
                        : AppColors.primary,
                  ),
                  onTap: alreadyAdded
                      ? null
                      : () {
                          onSelected(discipline);
                          Navigator.of(context).pop();
                        },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
