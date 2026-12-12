import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/catalog.dart';
import '../controllers/home_controller.dart';

class SemesterPage extends StatefulWidget {
  const SemesterPage({super.key, required this.controller});

  final HomeController controller;

  @override
  State<SemesterPage> createState() => _SemesterPageState();
}

class _SemesterPageState extends State<SemesterPage> {
  static const _days = ['SEG', 'TER', 'QUA', 'QUI', 'SEX', 'SÁB'];
  static const _periods = [
    ('M1', '07h'),
    ('M2', '07h50'),
    ('M3', '08h50'),
    ('M4', '09h40'),
    ('M5', '10h50'),
    ('M6', '11h40'),
  ];

  final _schedule = List<Discipline?>.filled(36, null);
  final _savedDisciplines = <Discipline>[];
  int _shift = 0;
  String? _selectedDisciplineCode;

  int get _scheduledCount =>
      _schedule.whereType<Discipline>().map((item) => item.code).toSet().length;

  int get _scheduledHours {
    final codes = _schedule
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
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
        children: [
          _buildHeader(),
          const SizedBox(height: 18),
          _buildShiftSelector(),
          const SizedBox(height: 18),
          Text(
            _shift == 0
                ? '07h às 12h30 · toque num horário livre para alocar'
                : _shift == 1
                ? '13h às 18h30 · toque num horário livre para alocar'
                : '18h50 às 22h30 · toque num horário livre para alocar',
            style: const TextStyle(
              color: AppColors.body,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _buildSchedule(),
          const SizedBox(height: 18),
          _buildSavedDisciplines(),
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
    bottomNavigationBar: _buildSaveBar(),
  );

  Widget _buildHeader() => Row(
    children: [
      Material(
        color: Colors.white,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: Navigator.of(context).pop,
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

  Widget _buildShiftSelector() => Container(
    height: 58,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(32),
    ),
    child: Row(
      children: [
        _shiftButton(0, 'Matutino'),
        _shiftButton(1, 'Vespertino'),
        _shiftButton(2, 'Noturno'),
      ],
    ),
  );

  Widget _shiftButton(int value, String label) => Expanded(
    child: GestureDetector(
      onTap: () => setState(() => _shift = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _shift == value ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: _shift == value ? Colors.white : AppColors.body,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );

  Widget _buildSchedule() => Column(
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
      for (var period = 0; period < _periods.length; period++)
        _buildScheduleRow(period),
    ],
  );

  Widget _buildScheduleRow(int period) => SizedBox(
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
                _periods[period].$1,
                style: const TextStyle(
                  color: AppColors.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                _periods[period].$2,
                style: const TextStyle(
                  color: AppColors.body,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        for (var day = 0; day < _days.length; day++)
          Expanded(child: _buildScheduleCell(day, period)),
      ],
    ),
  );

  Widget _buildScheduleCell(int day, int period) {
    final index = period * _days.length + day;
    final discipline = _schedule[index];
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: discipline == null ? Colors.white : AppColors.primary,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _toggleScheduleSlot(index),
          child: Center(
            child: discipline == null
                ? null
                : Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      discipline.code,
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

  Widget _buildSavedDisciplines() => Column(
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
            onPressed: _openDisciplinePicker,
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
      if (_savedDisciplines.isEmpty)
        Container(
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
        )
      else
        for (final discipline in _savedDisciplines)
          _buildSavedDiscipline(discipline),
    ],
  );

  Widget _buildSavedDiscipline(Discipline discipline) {
    final selected = discipline.code == _selectedDisciplineCode;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              setState(() => _selectedDisciplineCode = discipline.code),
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
                  onPressed: () => _removeDiscipline(discipline),
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.body,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveBar() {
    final enabled = _scheduledCount > 0;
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
                    '$_scheduledCount disciplinas',
                    style: const TextStyle(
                      color: AppColors.title,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '$_scheduledHours h no semestre',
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
                onPressed: enabled ? _saveSemester : null,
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

  void _toggleScheduleSlot(int index) {
    if (_schedule[index] != null) {
      setState(() => _schedule[index] = null);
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
    setState(() => _schedule[index] = discipline);
  }

  Future<void> _openDisciplinePicker() async {
    final disciplines = widget.controller.catalog.value?.disciplines ?? [];
    if (disciplines.isEmpty) {
      _showMessage('O catálogo ainda está carregando. Tente novamente.');
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.78,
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
                      onPressed: Navigator.of(sheetContext).pop,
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
                    final alreadyAdded = _savedDisciplines.any(
                      (item) => item.code == discipline.code,
                    );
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
                      subtitle: Text(
                        '${discipline.code} · ${discipline.hours}h',
                      ),
                      trailing: Icon(
                        alreadyAdded ? Icons.check : Icons.add,
                        color: alreadyAdded
                            ? const Color(0xFF388A70)
                            : AppColors.primary,
                      ),
                      onTap: alreadyAdded
                          ? null
                          : () {
                              setState(() {
                                _savedDisciplines.add(discipline);
                                _selectedDisciplineCode = discipline.code;
                              });
                              Navigator.of(sheetContext).pop();
                            },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _removeDiscipline(Discipline discipline) {
    setState(() {
      _savedDisciplines.removeWhere((item) => item.code == discipline.code);
      for (var index = 0; index < _schedule.length; index++) {
        if (_schedule[index]?.code == discipline.code) _schedule[index] = null;
      }
      if (_selectedDisciplineCode == discipline.code) {
        _selectedDisciplineCode = _savedDisciplines.firstOrNull?.code;
      }
    });
  }

  void _saveSemester() {
    _showMessage('Semestre salvo com sucesso.');
    Navigator.of(context).pop();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
