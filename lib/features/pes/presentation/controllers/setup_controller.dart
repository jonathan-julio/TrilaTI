import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../domain/entities/pes_area.dart';
import '../../domain/usecases/get_pes_areas.dart';
import '../../domain/usecases/save_selected_pes_areas.dart';
import '../../../curriculum/domain/entities/emphasis.dart';

class SetupController extends GetxController {
  SetupController(this._getAreas, this._saveSelected);

  final GetPesAreas _getAreas;
  final SaveSelectedPesAreas _saveSelected;

  final areas = <PesArea>[].obs;
  final selectedIds = <String>{}.obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  final error = RxnString();
  final selectedEmphasis = 'bti'.obs;
  List<Emphasis> get emphases => curriculumEmphases;

  bool get canConfirm => !isSaving.value;

  @override
  void onInit() {
    super.onInit();
    loadAreas();
  }

  Future<void> loadAreas() async {
    isLoading.value = true;
    error.value = null;
    try {
      areas.assignAll(await _getAreas());
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void toggle(String id) {
    if (!selectedIds.remove(id)) selectedIds.add(id);
  }

  void chooseEmphasis(String id) => selectedEmphasis.value = id;

  Future<void> confirm() async {
    if (!canConfirm) return;
    isSaving.value = true;
    try {
      await _saveSelected([selectedEmphasis.value]);
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar('Erro', e.toString());
    } finally {
      isSaving.value = false;
    }
  }
}
