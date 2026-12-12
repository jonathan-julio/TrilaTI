import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/login_controller.dart';
import '../widgets/login_illustration.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _Logo(),
            const LoginIllustration(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 32),
                    const _Headline(),
                    const SizedBox(height: 16),
                    const Text(
                      'Acompanhe o progresso no curso e encontre as '
                      'disciplinas certas para os seus interesses.',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: AppColors.body,
                      ),
                    ),
                    const Spacer(),
                    _SigaaButton(controller: controller),
                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Use seu acesso institucional da UFRN.',
                        style: TextStyle(fontSize: 12, color: AppColors.body),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        'Para estudantes de Tecnologia da Informação · UFRN',
                        style: TextStyle(fontSize: 11, color: AppColors.body),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.route, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          const Text(
            'TrilhaTI',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.title,
            ),
          ),
        ],
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 28,
      height: 1.2,
      fontWeight: FontWeight.w800,
      color: AppColors.title,
    );
    return Text.rich(
      const TextSpan(
        style: style,
        children: [
          TextSpan(text: 'Seu caminho no '),
          TextSpan(
            text: 'BTI',
            style: TextStyle(color: AppColors.primary),
          ),
          TextSpan(text: ', em um só lugar'),
        ],
      ),
    );
  }
}

class _SigaaButton extends StatelessWidget {
  const _SigaaButton({required this.controller});

  final LoginController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final loading = controller.isLoading.value;
      return Container(
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.only(bottom: 4),
        child: Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: loading ? null : controller.login,
            child: SizedBox(
              height: 56,
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.school,
                              size: 18,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Logar com o SIGAA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
