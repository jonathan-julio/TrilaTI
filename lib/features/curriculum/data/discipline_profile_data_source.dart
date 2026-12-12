import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/entities/discipline_profile.dart';

class DisciplineProfileDataSource {
  static const _asset = 'assets/data/perfis_disciplinas.json';

  Future<List<DisciplineProfile>> load() async {
    final rawProfiles = jsonDecode(await rootBundle.loadString(_asset)) as List;
    return rawProfiles
        .map((raw) => _fromJson(raw as Map<String, dynamic>))
        .toList(growable: false);
  }

  DisciplineProfile _fromJson(Map<String, dynamic> json) {
    final rawMedia = _map(json['midias']);
    final rawClassifications = _map(json['classificacoes']);
    final rawFaqs = json['perguntasFrequentes'] as List?;
    final rawMaterials = json['materiais'] as List?;

    return DisciplineProfile(
      id: _requiredString(json, 'id'),
      disciplineId: _requiredString(json, 'disciplinaId'),
      professorId: _requiredString(json, 'professorId'),
      portalUrl: _requiredString(json, 'portalUrl'),
      media: DisciplineMedia(
        trailerUrl: _nullableString(rawMedia['trailerUrl']),
        videoUrl: _nullableString(rawMedia['videoUrl']),
        podcastUrl: _nullableString(rawMedia['podcastUrl']),
        thumbnailUrl: _nullableString(rawMedia['thumbnailUrl']),
      ),
      summary: _nullableString(json['resumo']),
      classifications: DisciplineClassifications(
        classicalMethodology: _nullableInt(
          rawClassifications['metodologiaClassica'],
        ),
        activeMethodology: _nullableInt(rawClassifications['metodologiaAtiva']),
        examsAssessment: _nullableInt(rawClassifications['avaliacaoProvas']),
        activitiesAssessment: _nullableInt(
          rawClassifications['avaliacaoAtividades'],
        ),
        theoreticalApproach: _nullableInt(
          rawClassifications['abordagemTeorica'],
        ),
        practicalApproach: _nullableInt(rawClassifications['abordagemPratica']),
        socialDiscussion: _nullableInt(rawClassifications['discussaoSocial']),
        technicalDiscussion: _nullableInt(
          rawClassifications['discussaoTecnica'],
        ),
        individualActivities: _nullableInt(
          rawClassifications['atividadesIndividuais'],
        ),
        groupActivities: _nullableInt(rawClassifications['atividadesEmGrupo']),
        inPerson: _nullableInt(rawClassifications['presencial']),
        distanceLearning: _nullableInt(rawClassifications['ead']),
      ),
      desiredKnowledge: _nullableString(json['conhecimentosDesejados']),
      obstacles: _nullableString(json['obstaculos']),
      methodologies: _nullableString(json['metodologias']),
      faqs: [
        for (final raw in rawFaqs ?? const [])
          _faqFromJson(raw as Map<String, dynamic>),
      ],
      materials: [
        for (final raw in rawMaterials ?? const [])
          _materialFromJson(raw as Map<String, dynamic>),
      ],
      references: _nullableString(json['referencias']),
      portalSyllabus: _nullableString(json['ementaPortal']),
      feedbackUrl: _nullableString(json['comentariosUrl']),
    );
  }

  DisciplineProfileFaq _faqFromJson(Map<String, dynamic> json) =>
      DisciplineProfileFaq(
        question: _requiredString(json, 'pergunta'),
        answer: _requiredString(json, 'resposta'),
      );

  DisciplineProfileMaterial _materialFromJson(Map<String, dynamic> json) =>
      DisciplineProfileMaterial(
        name: _requiredString(json, 'nome'),
        url: _requiredString(json, 'url'),
      );

  Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('O campo "$key" do perfil é obrigatório.');
    }
    return value;
  }

  String? _nullableString(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  int? _nullableInt(Object? value) => (value as num?)?.toInt();
}
