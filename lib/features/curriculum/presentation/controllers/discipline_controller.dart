import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/catalog.dart';
import '../../domain/entities/discipline_profile.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/repositories/discipline_profile_repository.dart';

class DisciplineDetailsArguments {
  const DisciplineDetailsArguments({
    required this.discipline,
    required this.professor,
    required this.category,
  });

  final Discipline discipline;
  final String professor;
  final CatalogCategory category;
}

class DisciplineController extends GetxController {
  DisciplineController({
    required this.discipline,
    required this.professor,
    required this.category,
    required CatalogRepository catalogRepository,
    required DisciplineProfileRepository profileRepository,
  }) : _catalogRepository = catalogRepository,
       _profileRepository = profileRepository;

  final Discipline discipline;
  final String professor;
  final CatalogCategory category;
  final CatalogRepository _catalogRepository;
  final DisciplineProfileRepository _profileRepository;
  final isLoading = true.obs;
  final errorMessage = RxnString();
  final selectedTab = 0.obs;
  final selectedMedia = DisciplineMediaType.trailer.obs;
  final selectedProfessorId = RxnString();
  final profile = Rxn<DisciplineProfile>();
  Catalog? _catalog;
  List<DisciplineProfile> _profiles = const [];

  @override
  void onInit() {
    super.onInit();
    _loadDetails();
  }

  List<Professor> get professors => [
    for (final item in _catalog?.professors ?? const [])
      if (item.disciplineCodes.contains(discipline.code)) item,
  ];

  String get selectedProfessorName {
    final id = selectedProfessorId.value;
    for (final item in professors) {
      if (item.id == id) return item.name;
    }
    return professor == 'Professor não informado'
        ? 'Professor não informado'
        : professor;
  }

  String? get pesName {
    for (final area in _catalog?.areas ?? const []) {
      if (area.id == discipline.areaId) return area.name;
    }
    return null;
  }

  String? get selectedMediaUrl =>
      profile.value?.media.urlFor(selectedMedia.value);

  String? get selectedMediaVideoId => _youtubeVideoId(selectedMediaUrl);

  List<Discipline> get equivalentDisciplines {
    final codes = <String>[
      ...discipline.equivalentCodes,
      if (discipline.equivalentCodes.isEmpty &&
          discipline.equivalentDescription != null)
        ...RegExp(r'\b[A-Z]{2,}\d{4}\b')
            .allMatches(discipline.equivalentDescription!)
            .map((match) => match[0]!),
    ];
    final disciplinesByCode = {
      for (final item in _catalog?.disciplines ?? const <Discipline>[])
        item.code: item,
    };
    final uniqueCodes = <String>{};

    return [
      for (final code in codes)
        if (uniqueCodes.add(code))
          disciplinesByCode[code] ??
              Discipline(
                code: code,
                name: 'Código $code',
                hours: 60,
                type: 'CATÁLOGO',
                areaId: 'equivalentes',
                categoryId: category.id,
              ),
    ];
  }

  void selectTab(int index) => selectedTab.value = index;

  void selectMedia(DisciplineMediaType mediaType) {
    selectedMedia.value = mediaType;
  }

  void selectProfessor(String? professorId) {
    if (professorId == null ||
        !professors.any((item) => item.id == professorId)) {
      return;
    }
    selectedProfessorId.value = professorId;
    _refreshProfile();
  }

  Future<bool> openSelectedMedia() async {
    final url = selectedMediaUrl;
    if (url == null) return false;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<bool> openPortal() async {
    final portalUrl = profile.value?.portalUrl;
    if (portalUrl == null) return false;
    final uri = Uri.tryParse(portalUrl);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<bool> openFeedback() async {
    final feedbackUrl = profile.value?.feedbackUrl;
    if (feedbackUrl == null) return false;
    final uri = Uri.tryParse(feedbackUrl);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _loadDetails() async {
    try {
      final results = await Future.wait([
        _catalogRepository.load(),
        _profileRepository.load(),
      ]);
      _catalog = results[0] as Catalog;
      _profiles = results[1] as List<DisciplineProfile>;
      Professor? matchingProfessor;
      for (final item in professors) {
        if (item.name == professor) {
          matchingProfessor = item;
          break;
        }
      }
      selectedProfessorId.value = matchingProfessor?.id;
      _refreshProfile();
    } catch (error) {
      errorMessage.value = 'Não foi possível carregar os detalhes: $error';
    } finally {
      isLoading.value = false;
    }
  }

  void _refreshProfile() {
    final professorId = selectedProfessorId.value;
    if (professorId == null) {
      profile.value = null;
      return;
    }
    DisciplineProfile? matchingProfile;
    for (final item in _profiles) {
      if (item.disciplineId == discipline.code &&
          item.professorId == professorId) {
        matchingProfile = item;
        break;
      }
    }
    profile.value = matchingProfile;
  }

  String? _youtubeVideoId(String? url) {
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    if (uri.host == 'youtu.be' || uri.host == 'www.youtu.be') {
      final id = uri.pathSegments.firstOrNull;
      return _validYoutubeId(id);
    }
    if (uri.host != 'youtube.com' &&
        !uri.host.endsWith('.youtube.com') &&
        uri.host != 'youtube-nocookie.com' &&
        !uri.host.endsWith('.youtube-nocookie.com')) {
      return null;
    }
    if (uri.pathSegments.length >= 2 && uri.pathSegments.first == 'embed') {
      return _validYoutubeId(uri.pathSegments[1]);
    }
    return _validYoutubeId(uri.queryParameters['v']);
  }

  String? _validYoutubeId(String? value) =>
      value != null && RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(value)
      ? value
      : null;
}
