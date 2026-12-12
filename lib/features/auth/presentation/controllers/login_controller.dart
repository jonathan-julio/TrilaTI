import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../pes/domain/usecases/has_completed_setup.dart';
import '../../domain/usecases/login_with_sigaa.dart';

class LoginController extends GetxController {
  LoginController(this._loginWithSigaa, this._hasCompletedSetup);

  final LoginWithSigaa _loginWithSigaa;
  final HasCompletedSetup _hasCompletedSetup;

  final isLoading = false.obs;

  Future<void> login() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _loginWithSigaa();
      final configured = await _hasCompletedSetup();
      Get.offAllNamed(configured ? AppRoutes.home : AppRoutes.setup);
    } catch (e) {
      Get.snackbar('Erro', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
