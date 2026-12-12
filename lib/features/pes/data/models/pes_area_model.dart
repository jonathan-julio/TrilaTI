import '../../domain/entities/pes_area.dart';

class PesAreaModel extends PesArea {
  const PesAreaModel({
    required super.id,
    required super.name,
    required super.minHours,
    required super.requiredHours,
    required super.electiveMinHours,
    super.disciplines,
  });

  factory PesAreaModel.fromJson(Map<String, dynamic> json) => PesAreaModel(
    id: json['id'] as String,
    name: json['nome'] as String,
    minHours: json['cargaHorariaMinima'] as int,
    requiredHours: json['cargaHorariaObrigatoria'] as int,
    electiveMinHours: json['cargaHorariaOptativaMinima'] as int,
    disciplines: [
      for (final item in json['componentesCurriculares'] as List)
        PesDiscipline(
          code: item['codigo'] as String,
          name: item['nome'] as String,
          hours: item['cargaHoraria'] as int,
          type: item['tipo'] as String,
        ),
    ],
  );
}
