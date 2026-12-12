import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';

class SemesterSchedule extends StatelessWidget {
  const SemesterSchedule({
    super.key,
    required this.schedule,
    required this.shift,
    required this.onSlotTap,
  });

  static const _days = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB'];
  static const _periodsByShift = [
    [
      ('M1', '07h'),
      ('M2', '07h50'),
      ('M3', '08h50'),
      ('M4', '09h40'),
      ('M5', '10h50'),
      ('M6', '11h40'),
    ],
    [
      ('T1', '13h'),
      ('T2', '13h50'),
      ('T3', '14h50'),
      ('T4', '15h40'),
      ('T5', '16h50'),
      ('T6', '17h40'),
    ],
    [('N1', '18h50'), ('N2', '19h40'), ('N3', '20h40'), ('N4', '21h30')],
  ];

  final List<Discipline?> schedule;
  final int shift;
  final ValueChanged<int> onSlotTap;

  List<(String, String)> get periods =>
      _periodsByShift[shift.clamp(0, _periodsByShift.length - 1)];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          const SizedBox(width: 58),
          for (final day in _days)
            Expanded(
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(
                    color: AppColors.body,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: 5),
      for (var period = 0; period < periods.length; period++)
        _ScheduleRow(
          period: periods[period],
          schedule: schedule,
          periodIndex: period,
          onSlotTap: onSlotTap,
        ),
    ],
  );
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    required this.period,
    required this.schedule,
    required this.periodIndex,
    required this.onSlotTap,
  });

  final (String, String) period;
  final List<Discipline?> schedule;
  final int periodIndex;
  final ValueChanged<int> onSlotTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 64,
    child: Row(
      children: [
        SizedBox(
          width: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                period.$1,
                style: const TextStyle(
                  color: AppColors.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                period.$2,
                style: const TextStyle(
                  color: AppColors.body,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        for (var day = 0; day < 6; day++)
          Expanded(
            child: _ScheduleCell(
              discipline: schedule[periodIndex * 6 + day],
              onTap: () => onSlotTap(periodIndex * 6 + day),
            ),
          ),
      ],
    ),
  );
}

class _ScheduleCell extends StatelessWidget {
  const _ScheduleCell({required this.discipline, required this.onTap});

  final Discipline? discipline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: Material(
      color: discipline == null ? Colors.white : AppColors.primary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: discipline == null
              ? null
              : Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    discipline!.code,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
        ),
      ),
    ),
  );
}
