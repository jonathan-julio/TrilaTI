class PesArea {
  const PesArea({
    required this.id,
    required this.name,
    required this.minHours,
    required this.requiredHours,
    required this.electiveMinHours,
    this.disciplines = const [],
  });

  final String id;
  final String name;
  final int minHours;
  final int requiredHours;
  final int electiveMinHours;
  final List<PesDiscipline> disciplines;
}

class PesDiscipline {
  const PesDiscipline({
    required this.code,
    required this.name,
    required this.hours,
    required this.type,
  });

  final String code;
  final String name;
  final int hours;
  final String type;
}
