import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../curriculum/domain/entities/emphasis.dart';
import '../controllers/setup_controller.dart';

class SetupPage extends GetView<SetupController> {
  const SetupPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escolha seu caminho no BTI',
              style: TextStyle(
                fontSize: 28,
                height: 1.15,
                fontWeight: FontWeight.w800,
                color: AppColors.title,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Você pode mudar essa escolha depois. Vamos montar sua grade a partir dela.',
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                color: AppColors.body,
              ),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: ListView.separated(
                itemCount: controller.emphases.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (_, i) => Obx(
                  () => _Card(
                    emphasis: controller.emphases[i],
                    selected:
                        controller.selectedEmphasis.value ==
                        controller.emphases[i].id,
                    onTap: () =>
                        controller.chooseEmphasis(controller.emphases[i].id),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(
              () => SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: controller.canConfirm ? controller.confirm : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: controller.isSaving.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Começar minha trilha',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.emphasis,
    required this.selected,
    required this.onTap,
  });
  final Emphasis emphasis;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? Color(emphasis.color) : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(emphasis.color).withAlpha(25),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                emphasis.icon,
                style: TextStyle(fontSize: 25, color: Color(emphasis.color)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    emphasis.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.title,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    emphasis.description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      color: AppColors.body,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? Color(emphasis.color) : AppColors.body,
            ),
          ],
        ),
      ),
    ),
  );
}
