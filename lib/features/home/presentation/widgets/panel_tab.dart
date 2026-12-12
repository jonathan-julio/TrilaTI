import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../curriculum/domain/entities/academic_progress.dart';
import '../../../curriculum/domain/entities/emphasis.dart';
import '../../../pes/domain/usecases/get_pes_areas.dart';
import '../controllers/home_controller.dart';
import '../pages/academic_curriculum_page.dart';
import '../pages/pes_academic_page.dart';
import '../pages/pes_progress_page.dart';

class PanelTab extends StatelessWidget {
  const PanelTab({
    super.key,
    required this.controller,
    required this.progress,
    required this.progressError,
  });

  final HomeController controller;
  final AcademicProgress progress;
  final String? progressError;

  void _showUnavailable(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Funcionalidade em breve.')));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
    children: [
      const Text(
        'Meu painel',
        style: TextStyle(
          color: AppColors.title,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ÊNFASE ATUAL',
                        style: TextStyle(
                          color: AppColors.body,
                          fontSize: 10,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        controller.emphasis.value.name,
                        style: const TextStyle(
                          color: AppColors.title,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    isDismissible: false,
                    enableDrag: false,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        _ChangeEmphasisSheet(controller: controller),
                  ),
                  icon: const Icon(Icons.swap_horiz, size: 20),
                  label: const Text('Trocar'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.background,
                    foregroundColor: AppColors.title,
                    textStyle: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progressError == null ? progress.fraction : 0,
                minHeight: 8,
                backgroundColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Progresso do curso',
                    style: TextStyle(
                      color: AppColors.body,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  progressError == null
                      ? '${progress.percentage}% · ${progress.completed}/${progress.total}'
                      : 'Indisponível',
                  style: const TextStyle(
                    color: AppColors.body,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (progressError == null) ...[
              const SizedBox(height: 4),
              const Text(
                'Disciplinas nomeadas concluídas; optativas genéricas não incluídas.',
                style: TextStyle(color: AppColors.body, fontSize: 11),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () =>
              Get.to(() => AcademicCurriculumPage(controller: controller)),
          borderRadius: BorderRadius.circular(22),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                _PanelIcon(
                  icon: Icons.school_outlined,
                  background: Color(0xFFE5EBFF),
                  color: AppColors.primary,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preencher currículo acadêmico',
                        style: TextStyle(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Marque suas disciplinas matriculadas ou concluídas',
                        style: TextStyle(color: AppColors.body, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () => Get.to(
            () => PesAcademicPage(
              controller: controller,
              getAreas: Get.find<GetPesAreas>(),
            ),
          ),
          borderRadius: BorderRadius.circular(22),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                _PanelIcon(
                  icon: Icons.workspace_premium_outlined,
                  background: Color(0xFFE1F2EC),
                  color: Color(0xFF388A70),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preencher currículo dos PES',
                        style: TextStyle(
                          color: AppColors.title,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Marque suas disciplinas em cada PES',
                        style: TextStyle(color: AppColors.body, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Material(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () => Get.toNamed(AppRoutes.semester),
          borderRadius: BorderRadius.circular(24),
          child: const Padding(
            padding: EdgeInsets.all(18),
            child: Row(
              children: [
                _PanelIcon(
                  icon: Icons.calendar_today_outlined,
                  background: AppColors.title,
                  color: Colors.white,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Montar meu semestre',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Encaixe suas disciplinas salvas no horário da semana',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (title, subtitle, icon, background, color) in const [
                (
                  'Disciplinas salvas',
                  'Em breve',
                  Icons.bookmark_border,
                  Color(0xFFE5EBFF),
                  AppColors.primary,
                ),
                (
                  'Progresso nos PES',
                  'Estudos secundários',
                  Icons.workspace_premium_outlined,
                  Color(0xFFE1F2EC),
                  Color(0xFF388A70),
                ),
                (
                  'Índices',
                  'Estudos secundários',
                  Icons.percent,
                  Color(0xFFECE8FF),
                  Color(0xFF7254FF),
                ),
                (
                  'Assistente virtual',
                  'Estudos secundários',
                  Icons.auto_awesome,
                  Color(0xFFF9E5EC),
                  Color(0xFFC63860),
                ),
              ])
                SizedBox(
                  width: width,
                  child: _PanelCard(
                    title: title,
                    subtitle: subtitle,
                    icon: icon,
                    background: background,
                    color: color,
                    onTap: title == 'Progresso nos PES'
                        ? () => Get.to(
                            () => PesProgressPage(
                              controller: controller,
                              getAreas: Get.find<GetPesAreas>(),
                            ),
                          )
                        : () => _showUnavailable(context),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class _PanelIcon extends StatelessWidget {
  const _PanelIcon({
    required this.icon,
    required this.background,
    required this.color,
  });

  final IconData icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Icon(icon, color: color),
  );
}

class _PanelCard extends StatelessWidget {
  const _PanelCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PanelIcon(icon: icon, background: background, color: color),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.title,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.body,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ChangeEmphasisSheet extends StatefulWidget {
  const _ChangeEmphasisSheet({required this.controller});

  final HomeController controller;

  @override
  State<_ChangeEmphasisSheet> createState() => _ChangeEmphasisSheetState();
}

class _ChangeEmphasisSheetState extends State<_ChangeEmphasisSheet> {
  late Emphasis selected = widget.controller.emphasis.value;
  bool saving = false;
  String? error;

  Future<void> _confirm() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await widget.controller.changeEmphasis(selected);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'Não foi possível salvar a escolha. Tente novamente.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Trocar de ênfase',
                style: TextStyle(
                  color: AppColors.title,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sua trilha de disciplinas obrigatórias muda de acordo com a ênfase.',
                style: TextStyle(
                  color: AppColors.body,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              for (final emphasis in curriculumEmphases) ...[
                Material(
                  color: selected.id == emphasis.id
                      ? Colors.white
                      : const Color(0xFFF3F5FC),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: saving
                        ? null
                        : () => setState(() => selected = emphasis),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected.id == emphasis.id
                              ? AppColors.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected.id == emphasis.id
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: selected.id == emphasis.id
                                ? AppColors.primary
                                : const Color(0xFFA8B5D3),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              emphasis.name,
                              style: const TextStyle(
                                color: AppColors.title,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (widget.controller.emphasis.value.id ==
                              emphasis.id)
                            const Text(
                              'ATUAL',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (error != null) ...[
                Text(error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: saving
                            ? null
                            : () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.background,
                          foregroundColor: AppColors.title,
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: saving ? null : _confirm,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(saving ? 'Salvando...' : 'Confirmar troca'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
