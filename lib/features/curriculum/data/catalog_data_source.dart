import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/entities/catalog.dart';

class CatalogDataSource {
  static const _curriculumAsset = 'assets/data/pes_imd_ufrn.json';
  static const _disciplinesAsset = 'assets/data/disciplinas.json';
  static const _professorsAsset = 'assets/data/professores/professores.json';

  Future<Catalog> load() async {
    final curriculumJson =
        jsonDecode(await rootBundle.loadString(_curriculumAsset))
            as Map<String, dynamic>;
    final professorsJson =
        jsonDecode(await rootBundle.loadString(_professorsAsset)) as List;
    final supplementalDisciplines =
        jsonDecode(await rootBundle.loadString(_disciplinesAsset)) as List;

    final disciplinesByCode = <String, Discipline>{};
    final categories = _categories;
    final areas = <CatalogArea>[];
    for (final rawArea in curriculumJson['gradesCurriculares'] as List) {
      final area = rawArea as Map<String, dynamic>;
      final areaId = area['id'] as String;
      final areaName = area['nome'] as String;
      final components = area['componentesCurriculares'] as List;
      for (final rawDiscipline in components) {
        final discipline = rawDiscipline as Map<String, dynamic>;
        final code = discipline['codigo'] as String;
        final categoryId = _categoryFor(code, discipline['nome'] as String);
        disciplinesByCode[code] = Discipline(
          code: code,
          name: discipline['nome'] as String,
          hours: (discipline['cargaHoraria'] as num).toInt(),
          type: discipline['tipo'] as String,
          areaId: areaId,
          categoryId: categoryId,
        );
      }
      areas.add(
        CatalogArea(
          id: areaId,
          name: areaName,
          disciplineCount: components.length,
        ),
      );
    }

    for (final rawDiscipline in supplementalDisciplines) {
      final discipline = rawDiscipline as Map<String, dynamic>;
      final code = discipline['id'] as String;
      final existing = disciplinesByCode[code];
      disciplinesByCode[code] = Discipline(
        code: code,
        name: existing?.name ?? discipline['nome'] as String,
        hours:
            existing?.hours ??
            (discipline['cargaHoraria'] as num? ?? 60).toInt(),
        type: existing?.type ?? discipline['tipo'] as String? ?? 'CATALOGO',
        areaId: existing?.areaId ?? 'portal',
        categoryId:
            existing?.categoryId ??
            _categoryFor(code, discipline['nome'] as String),
        ementa: _nullableString(discipline['ementa']) ?? existing?.ementa,
        equivalentCodes: _stringList(discipline['equivalentes']),
        prerequisiteCodes: _stringList(discipline['preRequisitos']),
        corequisiteCodes: _stringList(discipline['coRequisitos']),
        equivalentDescription: _description(
          discipline['equivalentesDescricao'],
          discipline['equivalentes'],
        ),
        prerequisiteDescription: _description(
          discipline['preRequisitosDescricao'],
          discipline['preRequisitos'],
        ),
        corequisiteDescription: _description(
          discipline['coRequisitosDescricao'],
          discipline['coRequisitos'],
        ),
      );
    }

    final professors = professorsJson.map((raw) {
      final professor = raw as Map<String, dynamic>;
      return Professor(
        id: professor['id'] as String,
        name: professor['nome'] as String,
        disciplineCodes: [
          for (final code in (professor['disciplinas'] as List? ?? const []))
            code as String,
        ],
      );
    }).toList();

    final professorDisciplineCodes = {
      for (final professor in professors) ...professor.disciplineCodes,
    };
    for (final code in professorDisciplineCodes) {
      if (disciplinesByCode.containsKey(code)) continue;
      disciplinesByCode[code] = Discipline(
        code: code,
        name: 'Código $code',
        hours: 60,
        type: 'CATÁLOGO',
        areaId: 'professores',
        categoryId: _categoryFor(code, ''),
      );
    }

    return Catalog(
      disciplines: disciplinesByCode.values.toList()
        ..sort((a, b) => a.name.compareTo(b.name)),
      professors: professors..sort((a, b) => a.name.compareTo(b.name)),
      areas: areas,
      categories: categories,
    );
  }

  static String? _nullableString(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static List<String> _stringList(Object? value) => [
    for (final item in value as List? ?? const [])
      if (item is String && item.isNotEmpty) item,
  ];

  static String? _description(Object? value, Object? fallback) {
    final description = _nullableString(value);
    if (description != null) return description;
    final values = _stringList(fallback);
    return values.isEmpty ? null : values.join('\n');
  }

  static const _categories = <CatalogCategory>[
    CatalogCategory(
      id: 'dados',
      name: 'Ciência de Dados',
      color: Color(0xFFE42664),
      icon: Icons.bar_chart_rounded,
    ),
    CatalogCategory(
      id: 'ia',
      name: 'Inteligência Artificial',
      color: Color(0xFF6848EE),
      icon: Icons.auto_awesome,
    ),
    CatalogCategory(
      id: 'software',
      name: 'Desenvolvimento de Software',
      color: Color(0xFF2868F1),
      icon: Icons.code_rounded,
    ),
    CatalogCategory(
      id: 'seguranca',
      name: 'Cibersegurança',
      color: Color(0xFF21916F),
      icon: Icons.shield_outlined,
    ),
    CatalogCategory(
      id: 'jogos',
      name: 'Jogos',
      color: Color(0xFFD04B13),
      icon: Icons.play_arrow_rounded,
    ),
    CatalogCategory(
      id: 'educacao',
      name: 'Educação',
      color: Color(0xFF9B32C9),
      icon: Icons.school_outlined,
    ),
    CatalogCategory(
      id: 'computacao',
      name: 'Computação',
      color: Color(0xFF3732C5),
      icon: Icons.desktop_windows_outlined,
    ),
    CatalogCategory(
      id: 'matematica',
      name: 'Matemática e Lógica',
      color: Color(0xFF218897),
      icon: Icons.functions_rounded,
    ),
  ];

  static String _categoryFor(String code, String name) {
    final text = '$code $name'.toLowerCase();
    if (text.contains('educa') || text.contains('pedag')) return 'educacao';
    if (text.contains('jog')) return 'jogos';
    if (text.contains('inteligência') ||
        text.contains('machine') ||
        text.contains('aprendizado') ||
        text.contains('neural')) {
      return 'ia';
    }
    if (text.contains('segurança') ||
        text.contains('privacidade') ||
        text.contains('ciber') ||
        text.contains('ccna3')) {
      return 'seguranca';
    }
    if (text.contains('dados') ||
        text.contains('estat') ||
        text.contains('bioinform') ||
        text.contains('probabilidade') ||
        text.contains('banco de dados') ||
        text.contains('redes')) {
      return 'dados';
    }
    if (text.contains('matem') ||
        text.contains('cálculo') ||
        text.contains('lógica') ||
        text.contains('combinat')) {
      return 'matematica';
    }
    if (text.contains('program') ||
        text.contains('software') ||
        text.contains('web') ||
        text.contains('engenharia') ||
        text.contains('internet das coisas') ||
        text.contains('iot') ||
        text.contains('blockchain') ||
        text.contains('projeto') ||
        text.contains('plataforma') ||
        text.contains('aplicaç') ||
        text.contains('computação elástica') ||
        text.contains('hardware') ||
        text.contains('ccna')) {
      return 'software';
    }
    if (code.startsWith('DBQ') ||
        code.startsWith('IMD04') ||
        code.startsWith('IMD05') ||
        code.startsWith('IMD06')) {
      return 'dados';
    }
    if (code.startsWith('MAT') ||
        code.startsWith('IMD100') ||
        const {
          'IMD0024',
          'IMD0028',
          'IMD0029',
          'IMD0033',
          'IMD0034',
          'IMD0038',
          'IMD0039',
        }.contains(code)) {
      return 'matematica';
    }
    if (code.startsWith('IMD07') ||
        code.startsWith('IMD09') ||
        code.startsWith('IMD11') ||
        code.startsWith('IMD13')) {
      return 'software';
    }
    return 'computacao';
  }
}
