enum DisciplineMediaType { trailer, video, podcast }

class DisciplineMedia {
  const DisciplineMedia({
    this.trailerUrl,
    this.videoUrl,
    this.podcastUrl,
    this.thumbnailUrl,
  });

  final String? trailerUrl;
  final String? videoUrl;
  final String? podcastUrl;
  final String? thumbnailUrl;

  String? urlFor(DisciplineMediaType type) => switch (type) {
    DisciplineMediaType.trailer => trailerUrl,
    DisciplineMediaType.video => videoUrl,
    DisciplineMediaType.podcast => podcastUrl,
  };
}

class DisciplineClassifications {
  const DisciplineClassifications({
    this.classicalMethodology,
    this.activeMethodology,
    this.examsAssessment,
    this.activitiesAssessment,
    this.theoreticalApproach,
    this.practicalApproach,
    this.socialDiscussion,
    this.technicalDiscussion,
    this.individualActivities,
    this.groupActivities,
    this.inPerson,
    this.distanceLearning,
  });

  final int? classicalMethodology;
  final int? activeMethodology;
  final int? examsAssessment;
  final int? activitiesAssessment;
  final int? theoreticalApproach;
  final int? practicalApproach;
  final int? socialDiscussion;
  final int? technicalDiscussion;
  final int? individualActivities;
  final int? groupActivities;
  final int? inPerson;
  final int? distanceLearning;
}

class DisciplineProfileFaq {
  const DisciplineProfileFaq({required this.question, required this.answer});

  final String question;
  final String answer;
}

class DisciplineProfileMaterial {
  const DisciplineProfileMaterial({required this.name, required this.url});

  final String name;
  final String url;
}

class DisciplineProfile {
  const DisciplineProfile({
    required this.id,
    required this.disciplineId,
    required this.professorId,
    required this.portalUrl,
    required this.media,
    required this.classifications,
    this.summary,
    this.desiredKnowledge,
    this.obstacles,
    this.methodologies,
    this.faqs = const [],
    this.materials = const [],
    this.references,
    this.portalSyllabus,
    this.feedbackUrl,
  });

  final String id;
  final String disciplineId;
  final String professorId;
  final String portalUrl;
  final DisciplineMedia media;
  final String? summary;
  final DisciplineClassifications classifications;
  final String? desiredKnowledge;
  final String? obstacles;
  final String? methodologies;
  final List<DisciplineProfileFaq> faqs;
  final List<DisciplineProfileMaterial> materials;
  final String? references;
  final String? portalSyllabus;
  final String? feedbackUrl;
}
