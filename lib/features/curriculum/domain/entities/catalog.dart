import 'package:flutter/material.dart';

class Catalog {
  const Catalog({
    required this.disciplines,
    required this.professors,
    required this.areas,
    required this.categories,
  });

  final List<Discipline> disciplines;
  final List<Professor> professors;
  final List<CatalogArea> areas;
  final List<CatalogCategory> categories;
}

class Discipline {
  const Discipline({
    required this.code,
    required this.name,
    required this.hours,
    required this.type,
    required this.areaId,
    required this.categoryId,
    this.ementa,
    this.equivalentCodes = const [],
    this.prerequisiteCodes = const [],
    this.corequisiteCodes = const [],
    this.equivalentDescription,
    this.prerequisiteDescription,
    this.corequisiteDescription,
  });

  final String code;
  final String name;
  final int hours;
  final String type;
  final String areaId;
  final String categoryId;
  final String? ementa;
  final List<String> equivalentCodes;
  final List<String> prerequisiteCodes;
  final List<String> corequisiteCodes;
  final String? equivalentDescription;
  final String? prerequisiteDescription;
  final String? corequisiteDescription;
}

class CatalogCategory {
  const CatalogCategory({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
  });

  final String id;
  final String name;
  final Color color;
  final IconData icon;
}

class Professor {
  const Professor({
    required this.id,
    required this.name,
    required this.disciplineCodes,
  });

  final String id;
  final String name;
  final List<String> disciplineCodes;
}

class CatalogArea {
  const CatalogArea({
    required this.id,
    required this.name,
    required this.disciplineCount,
  });

  final String id;
  final String name;
  final int disciplineCount;
}
