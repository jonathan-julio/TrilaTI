import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/semester_plan.dart';

class SemesterLocalDataSource {
  const SemesterLocalDataSource(this._prefs);

  static const _savedCodesKey = 'semester_saved_discipline_codes';
  static const _scheduleCodesKey = 'semester_schedule_codes';
  static const _schedulesByShiftKey = 'semester_schedule_codes_by_shift';
  static const _shiftKey = 'semester_shift';
  static const _selectedCodeKey = 'semester_selected_discipline_code';
  static const _shiftCount = 3;

  final SharedPreferences _prefs;

  SemesterPlan load() {
    final shift = (_prefs.getInt(_shiftKey) ?? 0).clamp(0, _shiftCount - 1);
    final schedules = _loadSchedules(shift);
    return SemesterPlan(
      savedDisciplineCodes: _prefs.getStringList(_savedCodesKey) ?? const [],
      scheduleCodesByShift: schedules,
      shift: shift,
      selectedDisciplineCode: _prefs.getString(_selectedCodeKey),
    );
  }

  Future<void> save(SemesterPlan plan) async {
    final encodedSchedules = jsonEncode(plan.scheduleCodesByShift);
    final results = await Future.wait([
      _prefs.setStringList(_savedCodesKey, plan.savedDisciplineCodes),
      _prefs.setString(_schedulesByShiftKey, encodedSchedules),
      _prefs.setStringList(
        _scheduleCodesKey,
        plan.scheduleCodesByShift[plan.shift],
      ),
      _prefs.setInt(_shiftKey, plan.shift),
      _prefs.setString(_selectedCodeKey, plan.selectedDisciplineCode ?? ''),
    ]);
    if (results.any((saved) => !saved)) {
      throw StateError('O armazenamento local recusou os dados.');
    }
  }

  List<List<String>> _loadSchedules(int selectedShift) {
    final stored = _prefs.getString(_schedulesByShiftKey);
    if (stored != null) {
      final decoded = jsonDecode(stored);
      if (decoded is! List) {
        throw const FormatException('Grades do semestre inválidas.');
      }
      final schedules = <List<String>>[];
      for (final schedule in decoded) {
        schedules.add(
          schedule is List ? schedule.whereType<String>().toList() : <String>[],
        );
      }
      while (schedules.length < _shiftCount) {
        schedules.add(<String>[]);
      }
      return schedules;
    }

    final schedules = [
      for (var index = 0; index < _shiftCount; index++) <String>[],
    ];
    schedules[selectedShift] = _prefs.getStringList(_scheduleCodesKey) ?? [];
    return schedules;
  }
}
