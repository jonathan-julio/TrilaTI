import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';
import '../../domain/entities/semester_plan.dart';
import '../../domain/usecases/get_semester_plan.dart';
import '../../domain/usecases/save_semester_plan.dart';
import '../controllers/home_controller.dart';
import '../widgets/discipline_picker_sheet.dart';
import '../widgets/saved_disciplines_section.dart';
import '../widgets/semester_header.dart';
import '../widgets/semester_save_bar.dart';
import '../widgets/semester_schedule.dart';
import '../widgets/semester_shift_selector.dart';

class SemesterPage extends StatefulWidget {
  const SemesterPage({
    super.key,
    required this.controller,
    required this.getPlan,
    required this.savePlan,
  });

  final HomeController controller;
  final GetSemesterPlan getPlan;
  final SaveSemesterPlan savePlan;

  @override
  State<SemesterPage> createState() => _SemesterPageState();
}

class _SemesterPageState extends State<SemesterPage> {
  static const _scheduleSize = 36;

  final _schedules = [
    for (var shift = 0; shift < 3; shift++)
      List<Discipline?>.filled(_scheduleSize, null),
  ];
  final _savedDisciplines = <Discipline>[];
  int _shift = 0;
  String? _selectedDisciplineCode;
  bool _isSaving = false;
  bool _hasRestored = false;
  StreamSubscription<Catalog?>? _catalogSubscription;

  @override
  void initState() {
    super.initState();
    _restoreWhenCatalogIsReady();
  }

  @override
  void dispose() {
    _catalogSubscription?.cancel();
    super.dispose();
  }

  int get _scheduledCount => _currentSchedule
      .whereType<Discipline>()
      .map((item) => item.code)
      .toSet()
      .length;

  int get _scheduledHours {
    final codes = _currentSchedule
        .whereType<Discipline>()
        .map((item) => item.code)
        .toSet();
    return _savedDisciplines
        .where((discipline) => codes.contains(discipline.code))
        .fold(0, (total, discipline) => total + discipline.hours);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
              children: [
                SemesterHeader(onBack: Navigator.of(context).pop),
                const SizedBox(height: 18),
                SemesterShiftSelector(
                  selectedShift: _shift,
                  onChanged: _changeShift,
                ),
                const SizedBox(height: 18),
                Text(
                  _shiftDescription,
                  style: const TextStyle(
                    color: AppColors.body,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                SemesterSchedule(
                  schedule: _currentSchedule,
                  shift: _shift,
                  onSlotTap: _toggleScheduleSlot,
                ),
                const SizedBox(height: 18),
                SavedDisciplinesSection(
                  disciplines: _savedDisciplines,
                  selectedCode: _selectedDisciplineCode,
                  onAdd: _openDisciplinePicker,
                  onSelect: (discipline) =>
                      setState(() => _selectedDisciplineCode = discipline.code),
                  onRemove: _removeDiscipline,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Escolha um item e toque nos horários da grade. Toque num '
                  'horário preenchido para remover. Falta algo? Use Adicionar.',
                  style: TextStyle(
                    color: AppColors.body,
                    fontSize: 16,
                    height: 1.55,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          SemesterSaveBar(
            scheduledCount: _scheduledCount,
            scheduledHours: _scheduledHours,
            isSaving: _isSaving,
            onSave: _saveSemester,
          ),
        ],
      ),
    ),
  );

  String get _shiftDescription => switch (_shift) {
    0 => '07h às 12h30 · toque num horário livre para alocar',
    1 => '13h às 18h30 · toque num horário livre para alocar',
    _ => '18h50 às 22h30 · toque num horário livre para alocar',
  };

  List<Discipline?> get _currentSchedule => _schedules[_shift];

  void _changeShift(int value) => setState(() => _shift = value);

  void _restoreWhenCatalogIsReady() {
    final catalog = widget.controller.catalog.value;
    if (catalog != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_hasRestored) _restoreSemester(catalog);
      });
      return;
    }

    _catalogSubscription = widget.controller.catalog.listen((catalog) {
      if (catalog != null && !_hasRestored) _restoreSemester(catalog);
    });
  }

  void _toggleScheduleSlot(int index) {
    if (_currentSchedule[index] != null) {
      setState(() => _currentSchedule[index] = null);
      return;
    }

    final code = _selectedDisciplineCode;
    if (code == null) {
      _showMessage('Escolha uma disciplina salva antes de alocar.');
      return;
    }
    final discipline = _savedDisciplines.firstWhere(
      (item) => item.code == code,
    );
    setState(() => _currentSchedule[index] = discipline);
  }

  Future<void> _openDisciplinePicker() async {
    final disciplines = widget.controller.catalog.value?.disciplines ?? [];
    if (disciplines.isEmpty) {
      _showMessage('O catálogo ainda está carregando. Tente novamente.');
      return;
    }

    await DisciplinePickerSheet.show(
      context: context,
      disciplines: disciplines,
      savedCodes: _savedDisciplines.map((item) => item.code).toSet(),
      onSelected: (discipline) {
        setState(() {
          _savedDisciplines.add(discipline);
          _selectedDisciplineCode = discipline.code;
        });
      },
    );
  }

  void _removeDiscipline(Discipline discipline) {
    setState(() {
      _savedDisciplines.removeWhere((item) => item.code == discipline.code);
      for (final schedule in _schedules) {
        for (var index = 0; index < schedule.length; index++) {
          if (schedule[index]?.code == discipline.code) schedule[index] = null;
        }
      }
      if (_selectedDisciplineCode == discipline.code) {
        _selectedDisciplineCode = _savedDisciplines.firstOrNull?.code;
      }
    });
  }

  Future<void> _saveSemester() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      await widget.savePlan(
        SemesterPlan(
          savedDisciplineCodes: [
            for (final discipline in _savedDisciplines) discipline.code,
          ],
          scheduleCodesByShift: [
            for (final schedule in _schedules)
              [for (final discipline in schedule) discipline?.code ?? ''],
          ],
          shift: _shift,
          selectedDisciplineCode: _selectedDisciplineCode,
        ),
      );
      if (!mounted) return;
      _showMessage('Semestre salvo com sucesso.');
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('Não foi possível salvar o semestre: $error');
    }
  }

  void _restoreSemester(Catalog catalog) {
    _hasRestored = true;
    final plan = widget.getPlan();
    final disciplinesByCode = {
      for (final discipline in catalog.disciplines) discipline.code: discipline,
    };
    final savedDisciplines = [
      for (final code in plan.savedDisciplineCodes) ?disciplinesByCode[code],
    ];
    for (
      var shift = 0;
      shift < _schedules.length && shift < plan.scheduleCodesByShift.length;
      shift++
    ) {
      final scheduleCodes = plan.scheduleCodesByShift[shift];
      for (
        var index = 0;
        index < _schedules[shift].length && index < scheduleCodes.length;
        index++
      ) {
        final code = scheduleCodes[index];
        if (code.isNotEmpty) _schedules[shift][index] = disciplinesByCode[code];
      }
    }

    _savedDisciplines
      ..clear()
      ..addAll(savedDisciplines);
    _shift = plan.shift.clamp(0, 2).toInt();
    _selectedDisciplineCode =
        savedDisciplines.any(
          (discipline) => discipline.code == plan.selectedDisciplineCode,
        )
        ? plan.selectedDisciplineCode
        : savedDisciplines.firstOrNull?.code;
    if (mounted) setState(() {});
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
