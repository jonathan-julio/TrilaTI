import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../curriculum/domain/entities/emphasis.dart';
import '../../../curriculum/domain/entities/catalog.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../../../curriculum/domain/repositories/academic_progress_repository.dart';
import '../../../curriculum/domain/repositories/catalog_repository.dart';
import '../../../curriculum/presentation/controllers/discipline_controller.dart';
import '../../../pes/domain/usecases/save_selected_pes_areas.dart';
import '../../../pes/domain/entities/pes_area.dart';
import '../utils/course_metadata.dart';

class HomeController extends GetxController {
  HomeController(
    this._catalogRepository,
    this._progressRepository, [
    this._saveSelectedPesAreas,
    this._prefs,
  ]);

  final CatalogRepository _catalogRepository;
  final AcademicProgressRepository _progressRepository;
  final SaveSelectedPesAreas? _saveSelectedPesAreas;
  final SharedPreferences? _prefs;

  SaveSelectedPesAreas get _saveSelected =>
      _saveSelectedPesAreas ?? Get.find<SaveSelectedPesAreas>();
  SharedPreferences get _preferences => _prefs ?? Get.find<SharedPreferences>();
  final currentTab = 0.obs;
  final catalog = Rxn<Catalog>();
  final query = ''.obs;
  final isLoadingCatalog = true.obs;
  final catalogError = RxnString();
  final emphasis = curriculumEmphases.first.obs;
  final academicStatuses = <String, AcademicStatus>{}.obs;
  final progressError = RxnString();
  final isSavingProgress = false.obs;

  @override
  void onInit() {
    super.onInit();
    final selectedIds = _preferences.getStringList('selected_pes_area_ids');
    final id =
        selectedIds?.firstOrNull ??
        _preferences.getString('selected_bti_emphasis') ??
        'bti';
    emphasis.value = emphasisById(id);
    loadAcademicProgress();
    loadCatalog();
  }

  void loadAcademicProgress() {
    try {
      academicStatuses.assignAll(_progressRepository.load());
      progressError.value = null;
    } catch (error) {
      progressError.value =
          'Não foi possível carregar o currículo acadêmico: $error';
    }
  }

  Future<void> updateAcademicStatus(String name, AcademicStatus? status) async {
    if (!isNamedCurriculumCourse(name) ||
        !emphasis.value.semesters.any((semester) => semester.contains(name))) {
      throw ArgumentError('Disciplina não encontrada na grade selecionada.');
    }
    await _saveAcademicStatus(name, status);
  }

  String pesStatusKey(PesDiscipline discipline) {
    for (final curriculum in curriculumEmphases) {
      for (final semester in curriculum.semesters) {
        for (final name in semester) {
          if (!isNamedCurriculumCourse(name)) continue;
          if (courseCode(name) == discipline.code) {
            return name;
          }
        }
      }
    }
    return 'pes:${discipline.code}';
  }

  Future<void> updatePesStatus(
    PesDiscipline discipline,
    AcademicStatus? status,
  ) => _saveAcademicStatus(pesStatusKey(discipline), status);

  Future<void> _saveAcademicStatus(String key, AcademicStatus? status) async {
    if (progressError.value != null) {
      throw StateError(
        'Não é possível salvar enquanto o currículo não for carregado.',
      );
    }
    if (isSavingProgress.value) {
      throw StateError('Aguarde o salvamento em andamento.');
    }
    isSavingProgress.value = true;
    try {
      final updated = Map<String, AcademicStatus>.of(academicStatuses);
      if (status == null) {
        updated.remove(key);
      } else {
        updated[key] = status;
      }
      await _progressRepository.save(updated);
      academicStatuses.assignAll(updated);
    } finally {
      isSavingProgress.value = false;
    }
  }

  void selectTab(int index) => currentTab.value = index;

  Future<void> changeEmphasis(Emphasis selection) async {
    await _saveSelected([selection.id]);
    emphasis.value = selection;
  }

  Future<void> loadCatalog() async {
    try {
      catalog.value = await _catalogRepository.load();
    } catch (error) {
      catalogError.value = 'Não foi possível carregar o catálogo: $error';
    } finally {
      isLoadingCatalog.value = false;
    }
  }

  void setQuery(String value) => query.value = value;

  List<Discipline> get filteredDisciplines {
    final data = catalog.value?.disciplines ?? const <Discipline>[];
    final normalized = query.value.trim().toLowerCase();
    if (normalized.isEmpty) return data.take(8).toList();
    return data
        .where(
          (discipline) =>
              discipline.name.toLowerCase().contains(normalized) ||
              discipline.code.toLowerCase().contains(normalized),
        )
        .toList();
  }

  List<Professor> get filteredProfessors {
    final data = catalog.value?.professors ?? const <Professor>[];
    final normalized = query.value.trim().toLowerCase();
    if (normalized.isEmpty) return data.take(4).toList();
    return data
        .where((professor) => professor.name.toLowerCase().contains(normalized))
        .take(8)
        .toList();
  }

  CatalogCategory? categoryById(String id) {
    for (final category in catalog.value?.categories ?? const []) {
      if (category.id == id) return category;
    }
    return null;
  }

  List<Discipline> disciplinesByCategory(String categoryId) =>
      (catalog.value?.disciplines ?? const [])
          .where((discipline) => discipline.categoryId == categoryId)
          .toList();

  String professorFor(Discipline discipline) {
    for (final professor in catalog.value?.professors ?? const []) {
      if (professor.disciplineCodes.contains(discipline.code)) {
        return professor.name;
      }
    }
    return 'Professor não informado';
  }

  Discipline disciplineForCourse(String name) {
    final data = catalog.value?.disciplines ?? const <Discipline>[];
    for (final discipline in data) {
      if (discipline.name == name) return discipline;
    }

    final code = courseCode(name);
    for (final discipline in data) {
      if (discipline.code == code && !discipline.name.startsWith('Código ')) {
        return discipline;
      }
    }

    String? categoryId;
    for (final discipline in data) {
      if (discipline.code == code) {
        categoryId = discipline.categoryId;
        break;
      }
    }
    final hours = int.tryParse(courseHours(name).replaceAll('h', '')) ?? 60;
    return Discipline(
      code: code,
      name: name,
      hours: hours,
      type: 'OBRIGATORIA',
      areaId: 'bti',
      categoryId: categoryId ?? 'computacao',
    );
  }

  void openDiscipline(Discipline discipline) {
    final category =
        categoryById(discipline.categoryId) ??
        const CatalogCategory(
          id: 'computacao',
          name: 'Computação',
          color: Color(0xFF3732C5),
          icon: Icons.desktop_windows_outlined,
        );
    Get.toNamed(
      AppRoutes.discipline,
      arguments: DisciplineDetailsArguments(
        discipline: discipline,
        professor: professorFor(discipline),
        category: category,
      ),
    );
  }
}
