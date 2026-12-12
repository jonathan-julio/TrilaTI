import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SemesterShiftSelector extends StatelessWidget {
  const SemesterShiftSelector({
    super.key,
    required this.selectedShift,
    required this.onChanged,
  });

  final int selectedShift;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 58,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(32),
    ),
    child: Row(
      children: [
        _ShiftButton(
          value: 0,
          label: 'Matutino',
          selectedShift: selectedShift,
          onChanged: onChanged,
        ),
        _ShiftButton(
          value: 1,
          label: 'Vespertino',
          selectedShift: selectedShift,
          onChanged: onChanged,
        ),
        _ShiftButton(
          value: 2,
          label: 'Noturno',
          selectedShift: selectedShift,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}

class _ShiftButton extends StatelessWidget {
  const _ShiftButton({
    required this.value,
    required this.label,
    required this.selectedShift,
    required this.onChanged,
  });

  final int value;
  final String label;
  final int selectedShift;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selectedShift == value
              ? AppColors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selectedShift == value ? Colors.white : AppColors.body,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}
