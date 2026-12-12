import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/catalog.dart';
import '../../domain/entities/discipline_profile.dart';
import '../controllers/discipline_controller.dart';

class DisciplinePage extends GetView<DisciplineController> {
  const DisciplinePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x99000000), Colors.transparent],
          ),
        ),
      ),
      leadingWidth: 72,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: 'Voltar',
            icon: const Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: Get.back,
          ),
        ),
      ),
    ),
    body: SafeArea(
      top: false,
      child: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              return _DetailsBody(controller: controller);
            }),
          ),
          _BottomActions(controller: controller),
        ],
      ),
    ),
  );
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({required this.controller});

  final DisciplineController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Obx(() {
          return Stack(
            children: [
              _MediaHeader(
                key: ValueKey((
                  controller.profile.value,
                  controller.selectedMedia.value,
                )),
                controller: controller,
                profile: controller.profile.value,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  key: const ValueKey('discipline-content-edge'),
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
        Container(
          key: const ValueKey('discipline-content'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          color: AppColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.errorMessage.value != null)
                _InfoMessage(message: controller.errorMessage.value!),
              Obx(() {
                controller.selectedProfessorId.value;
                return _DetailsHeader(controller: controller);
              }),
              const SizedBox(height: 18),
              _Tabs(controller: controller),
              const SizedBox(height: 20),
              _TabContent(controller: controller),
            ],
          ),
        ),
      ],
    );
  }
}

class _MediaHeader extends StatefulWidget {
  const _MediaHeader({
    super.key,
    required this.controller,
    required this.profile,
  });

  final DisciplineController controller;
  final DisciplineProfile? profile;

  @override
  State<_MediaHeader> createState() => _MediaHeaderState();
}

class _MediaHeaderState extends State<_MediaHeader> {
  YoutubePlayerController? _youtubeController;

  @override
  void dispose() {
    _youtubeController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final controller = widget.controller;
    final videoId = controller.selectedMediaVideoId;
    final thumbnail = videoId == null
        ? profile?.media.thumbnailUrl
        : 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';
    final selectedUrl = controller.selectedMediaUrl;
    final player = _youtubeController;
    if (player != null) {
      return Column(
        children: [
          SizedBox(
            height: MediaQuery.paddingOf(context).top,
            child: const ColoredBox(color: AppColors.title),
          ),
          YoutubePlayer(
            controller: player,
            aspectRatio: 16 / 9,
            autoFullScreen: false,
          ),
          ColoredBox(
            color: AppColors.title,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 34),
              child: _mediaChoices(controller, profile),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      key: const ValueKey('discipline-media-cover'),
      height: MediaQuery.paddingOf(context).top + 224,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumbnail != null)
            Image.network(
              thumbnail,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const _MediaPlaceholder(),
            )
          else
            const _MediaPlaceholder(),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0x99000000)],
              ),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(90),
                shape: BoxShape.circle,
              ),
              child: Material(
                color: selectedUrl == null ? AppColors.body : AppColors.primary,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip:
                      'Reproduzir ${_mediaLabel(controller.selectedMedia.value)}',
                  iconSize: 40,
                  onPressed: selectedUrl == null ? null : _openMedia,
                  color: Colors.white,
                  disabledColor: Colors.white54,
                  padding: const EdgeInsets.all(16),
                  icon: const Icon(Icons.play_arrow),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 38,
            child: _mediaChoices(controller, profile),
          ),
        ],
      ),
    );
  }

  Widget _mediaChoices(
    DisciplineController controller,
    DisciplineProfile? profile,
  ) => Row(
    children: [
      for (final media in DisciplineMediaType.values)
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: _MediaChoice(
            label: _mediaLabel(media),
            selected: controller.selectedMedia.value == media,
            enabled: profile?.media.urlFor(media) != null,
            onTap: () => controller.selectMedia(media),
          ),
        ),
    ],
  );

  Future<void> _openMedia() async {
    final videoId = widget.controller.selectedMediaVideoId;
    if (videoId != null) {
      setState(() {
        _youtubeController = YoutubePlayerController.fromVideoId(
          videoId: videoId,
          autoPlay: true,
          params: const YoutubePlayerParams(
            showControls: true,
            showFullscreenButton: true,
          ),
        );
      });
      return;
    }
    final didOpen = await widget.controller.openSelectedMedia();
    if (!didOpen && mounted) {
      Get.snackbar(
        'Mídia indisponível',
        'Não foi possível abrir esta mídia.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String _mediaLabel(DisciplineMediaType media) => switch (media) {
    DisciplineMediaType.trailer => 'Trailer',
    DisciplineMediaType.video => 'Vídeo',
    DisciplineMediaType.podcast => 'Podcast',
  };
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.title,
    child: Center(
      child: Icon(
        Icons.ondemand_video_outlined,
        size: 64,
        color: Colors.white.withAlpha(100),
      ),
    ),
  );
}

class _MediaChoice extends StatelessWidget {
  const _MediaChoice({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.primary : Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            color: selected
                ? Colors.white
                : enabled
                ? AppColors.title
                : AppColors.body.withAlpha(120),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({required this.controller});

  final DisciplineController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _Tag(label: controller.discipline.code, color: AppColors.title),
          _Tag(
            label: controller.category.name,
            color: controller.category.color,
          ),
          if (controller.pesName != null)
            _Tag(
              label: 'PES · ${controller.pesName}',
              color: const Color(0xFF168D79),
            ),
          _Tag(
            label: _typeLabel(controller.discipline.type),
            color: const Color(0xFFF0A91B),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        controller.discipline.name,
        style: const TextStyle(
          color: AppColors.title,
          fontSize: 25,
          height: 1.1,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 14),
      _ProfessorSelector(controller: controller),
    ],
  );

  String _typeLabel(String type) => switch (type.toUpperCase()) {
    'OBRIGATORIA' => 'Obrigatória',
    'OPTATIVA' => 'Optativa',
    _ => type,
  };
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withAlpha(22),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _ProfessorSelector extends StatelessWidget {
  const _ProfessorSelector({required this.controller});

  final DisciplineController controller;

  @override
  Widget build(BuildContext context) {
    final professors = controller.professors;
    if (professors.length <= 1) {
      return _ProfessorIdentity(name: controller.selectedProfessorName);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F6FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, color: Colors.white, size: 17),
            ),
          ),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.selectedProfessorId.value,
                isExpanded: true,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                hint: const Text('Selecione o professor'),
                items: [
                  for (final professor in professors)
                    DropdownMenuItem(
                      value: professor.id,
                      child: Text(
                        professor.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: controller.selectProfessor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfessorIdentity extends StatelessWidget {
  const _ProfessorIdentity({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const CircleAvatar(
        radius: 17,
        backgroundColor: Color(0xFFE7EEFF),
        child: Icon(Icons.person, color: AppColors.primary, size: 18),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.title,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.controller});

  final DisciplineController controller;

  @override
  Widget build(BuildContext context) => Obx(
    () => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final entry in const [
            (0, 'Resumo'),
            (1, 'Ementa'),
            (2, 'Perfil'),
            (3, 'Comentários'),
          ])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _TabChoice(
                key: ValueKey('discipline-tab-${entry.$1}'),
                label: entry.$2,
                selected: controller.selectedTab.value == entry.$1,
                onTap: () => controller.selectTab(entry.$1),
              ),
            ),
        ],
      ),
    ),
  );
}

class _TabChoice extends StatelessWidget {
  const _TabChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.primary : const Color(0xFFEAF0FF),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.title,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}

class _TabContent extends StatelessWidget {
  const _TabContent({required this.controller});

  final DisciplineController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final selectedTab = controller.selectedTab.value;
    final profile = controller.profile.value;
    return switch (selectedTab) {
      0 => _SummaryTab(controller: controller, profile: profile),
      1 => _SyllabusTab(controller: controller, profile: profile),
      2 => _ProfileTab(profile: profile),
      _ => _CommentsTab(controller: controller, profile: profile),
    };
  });
}

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({required this.controller, required this.profile});

  final DisciplineController controller;
  final DisciplineProfile? profile;

  @override
  Widget build(BuildContext context) {
    final classifications = profile?.classifications;
    final summary = profile?.summary;
    final metrics = <({String value, String label})>[
      (value: '${controller.discipline.hours}h', label: 'Carga horária'),
      if (classifications?.inPerson != null)
        (value: '${classifications!.inPerson}%', label: 'Presencial'),
      if (classifications?.practicalApproach != null)
        (
          value: '${classifications!.practicalApproach}%',
          label: 'Abordagem prática',
        ),
      if (classifications?.groupActivities != null)
        (
          value: '${classifications!.groupActivities}%',
          label: 'Atividades em grupo',
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Metrics(metrics: metrics),
        const SizedBox(height: 22),
        const _SectionTitle('Sobre a disciplina'),
        const SizedBox(height: 6),
        Text(
          summary ??
              (profile == null
                  ? 'Não há perfil do portal para este professor.'
                  : 'Resumo não informado pelo professor.'),
          style: const TextStyle(
            color: AppColors.body,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        if (profile != null) ...[
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _openPortal,
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Ver fonte no Portal das Disciplinas'),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openPortal() async {
    final didOpen = await controller.openPortal();
    if (!didOpen) {
      Get.snackbar(
        'Fonte indisponível',
        'Não foi possível abrir a ficha original.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.metrics});

  final List<({String value, String label})> metrics;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 600 ? 4 : 2;
      final width = (constraints.maxWidth - ((columns - 1) * 12)) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final metric in metrics)
            SizedBox(
              width: width,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metric.value,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        metric.label,
                        style: const TextStyle(
                          color: AppColors.body,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _SyllabusTab extends StatelessWidget {
  const _SyllabusTab({required this.controller, required this.profile});

  final DisciplineController controller;
  final DisciplineProfile? profile;

  @override
  Widget build(BuildContext context) {
    final syllabus = profile?.portalSyllabus ?? controller.discipline.ementa;
    if (syllabus == null || syllabus.isEmpty) {
      return const _UnavailableTab(
        title: 'Ementa não disponível',
        message: 'Não há uma ementa publicada para esta disciplina.',
      );
    }
    final topics = _topics(syllabus);
    final discipline = controller.discipline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Ementa'),
        const SizedBox(height: 10),
        for (var index = 0; index < topics.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TopicCard(index: index + 1, text: topics[index]),
          ),
        if (discipline.equivalentDescription != null)
          _RequirementCard(
            title: 'Disciplinas equivalentes',
            value: discipline.equivalentDescription!,
          ),
        if (discipline.prerequisiteDescription != null)
          _RequirementCard(
            title: 'Pré-requisitos',
            value: discipline.prerequisiteDescription!,
          ),
        if (discipline.corequisiteDescription != null)
          _RequirementCard(
            title: 'Co-requisitos',
            value: discipline.corequisiteDescription!,
          ),
      ],
    );
  }

  List<String> _topics(String value) {
    final cleaned = _removePortalSuffix(value);
    final lines = cleaned
        .split(RegExp(r'\r?\n+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    return lines.isEmpty ? [cleaned] : lines;
  }

  String _removePortalSuffix(String value) =>
      value.replaceFirst(RegExp(r'\s*Mostrar tudo\s*$'), '');
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
    decoration: BoxDecoration(
      color: const Color(0xFFF3F6FF),
      border: Border.all(color: const Color(0xFFD8E1F7)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$index',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.title,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class _RequirementCard extends StatelessWidget {
  const _RequirementCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.body,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ],
    ),
  );
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.profile});

  final DisciplineProfile? profile;

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return const _UnavailableTab(
        title: 'Perfil não disponível',
        message: 'Este professor ainda não possui uma ficha no portal.',
      );
    }

    final pairs = _classificationPairs(profile!.classifications);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pairs.isEmpty)
          const _UnavailableTab(
            title: 'Classificações não disponíveis',
            message: 'O portal não publicou indicadores para esta ficha.',
          )
        else ...[
          for (final pair in pairs)
            Padding(
              padding: const EdgeInsets.only(bottom: 26),
              child: _ClassificationPairBar(pair: pair),
            ),
        ],
        if (profile!.desiredKnowledge != null) ...[
          const SizedBox(height: 12),
          _TextSection(
            title: 'Conhecimentos desejados',
            value: profile!.desiredKnowledge!,
          ),
        ],
        if (profile!.obstacles != null) ...[
          const SizedBox(height: 16),
          _TextSection(
            title: 'Possíveis obstáculos',
            value: profile!.obstacles!,
          ),
        ],
      ],
    );
  }

  List<
    ({
      String title,
      String leftLabel,
      int leftValue,
      String rightLabel,
      int rightValue,
    })
  >
  _classificationPairs(DisciplineClassifications classifications) {
    final pairs =
        <
          ({
            String title,
            String leftLabel,
            int leftValue,
            String rightLabel,
            int rightValue,
          })
        >[];
    void addPair({
      required String title,
      required String leftLabel,
      required int? leftValue,
      required String rightLabel,
      required int? rightValue,
    }) {
      if (leftValue == null || rightValue == null) return;
      pairs.add((
        title: title,
        leftLabel: leftLabel,
        leftValue: leftValue,
        rightLabel: rightLabel,
        rightValue: rightValue,
      ));
    }

    addPair(
      title: 'Metodologias',
      leftLabel: 'Clássicas',
      leftValue: classifications.classicalMethodology,
      rightLabel: 'Ativas',
      rightValue: classifications.activeMethodology,
    );
    addPair(
      title: 'Avaliação',
      leftLabel: 'Provas',
      leftValue: classifications.examsAssessment,
      rightLabel: 'Atividades',
      rightValue: classifications.activitiesAssessment,
    );
    addPair(
      title: 'Abordagem',
      leftLabel: 'Teórica',
      leftValue: classifications.theoreticalApproach,
      rightLabel: 'Prática',
      rightValue: classifications.practicalApproach,
    );
    addPair(
      title: 'Discussão',
      leftLabel: 'Social',
      leftValue: classifications.socialDiscussion,
      rightLabel: 'Técnica',
      rightValue: classifications.technicalDiscussion,
    );
    addPair(
      title: 'Atividades',
      leftLabel: 'Individuais',
      leftValue: classifications.individualActivities,
      rightLabel: 'Em grupo',
      rightValue: classifications.groupActivities,
    );
    addPair(
      title: 'Carga horária',
      leftLabel: 'Presencial',
      leftValue: classifications.inPerson,
      rightLabel: 'EAD',
      rightValue: classifications.distanceLearning,
    );
    return pairs;
  }
}

class _ClassificationPairBar extends StatelessWidget {
  const _ClassificationPairBar({required this.pair});

  final ({
    String title,
    String leftLabel,
    int leftValue,
    String rightLabel,
    int rightValue,
  })
  pair;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        pair.title,
        style: const TextStyle(
          color: AppColors.title,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 10),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pair.leftValue > 0)
                Expanded(
                  flex: pair.leftValue,
                  child: const ColoredBox(color: AppColors.primary),
                ),
              if (pair.leftValue > 0 && pair.rightValue > 0)
                const SizedBox(
                  width: 4,
                  child: ColoredBox(color: Colors.white),
                ),
              if (pair.rightValue > 0)
                Expanded(
                  flex: pair.rightValue,
                  child: const ColoredBox(color: Color(0xFFFFB31A)),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${pair.leftLabel} ${pair.leftValue}%',
            style: const TextStyle(color: AppColors.primary, fontSize: 16),
          ),
          Text(
            '${pair.rightLabel} ${pair.rightValue}%',
            style: const TextStyle(color: Color(0xFFB36B00), fontSize: 16),
          ),
        ],
      ),
    ],
  );
}

class _CommentsTab extends StatelessWidget {
  const _CommentsTab({required this.controller, required this.profile});

  final DisciplineController controller;
  final DisciplineProfile? profile;

  @override
  Widget build(BuildContext context) {
    if (profile == null) {
      return const _UnavailableTab(
        title: 'Comentários indisponíveis',
        message: 'Este professor ainda não possui uma ficha no portal.',
      );
    }
    final feedbackUrl = profile?.feedbackUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Comentários'),
        const SizedBox(height: 8),
        const Text(
          'O portal não publica comentários abertos nesta ficha. '
          'Você pode enviar sua opinião pelo formulário oficial.',
          style: TextStyle(color: AppColors.body, fontSize: 14, height: 1.5),
        ),
        if (feedbackUrl != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _openFeedback,
              icon: const Icon(Icons.rate_review_outlined, size: 16),
              label: const Text('Enviar opinião'),
            ),
          ),
      ],
    );
  }

  Future<void> _openFeedback() async {
    final didOpen = await controller.openFeedback();
    if (!didOpen) {
      Get.snackbar(
        'Formulário indisponível',
        'Não foi possível abrir o formulário de opinião.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

class _TextSection extends StatelessWidget {
  const _TextSection({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(title),
      const SizedBox(height: 6),
      Text(
        value,
        style: const TextStyle(
          color: AppColors.body,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: AppColors.title,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _UnavailableTab extends StatelessWidget {
  const _UnavailableTab({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFFF3F6FF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.title,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          message,
          style: const TextStyle(
            color: AppColors.body,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    ),
  );
}

class _InfoMessage extends StatelessWidget {
  const _InfoMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Text(
      message,
      style: const TextStyle(color: Colors.deepOrange, fontSize: 12),
    ),
  );
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({required this.controller});

  final DisciplineController controller;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
    decoration: const BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              backgroundColor: AppColors.surface,
              barrierColor: Colors.black54,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              builder: (_) => _EquivalentDisciplinesSheet(
                disciplines: controller.equivalentDisciplines,
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Ver equivalentes'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton(
            onPressed: null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Adicionar ao plano'),
          ),
        ),
      ],
    ),
  );
}

class _EquivalentDisciplinesSheet extends StatelessWidget {
  const _EquivalentDisciplinesSheet({required this.disciplines});

  final List<Discipline> disciplines;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Disciplinas equivalentes',
            style: TextStyle(
              color: AppColors.title,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Você também pode cumprir este componente com:',
            style: TextStyle(color: AppColors.body, fontSize: 12),
          ),
          const SizedBox(height: 14),
          if (disciplines.isEmpty)
            const Text(
              'Nenhuma disciplina equivalente encontrada.',
              style: TextStyle(color: AppColors.body, fontSize: 13),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .45,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: disciplines.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, index) =>
                    _EquivalentDisciplineCard(discipline: disciplines[index]),
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton(
              onPressed: Navigator.of(context).pop,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Fechar'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _EquivalentDisciplineCard extends StatelessWidget {
  const _EquivalentDisciplineCard({required this.discipline});

  final Discipline discipline;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 11, 10, 11),
    decoration: BoxDecoration(
      color: const Color(0xFFF3F6FF),
      border: Border.all(color: const Color(0xFFD8E1F7)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${discipline.code} · ${discipline.hours}h',
                style: const TextStyle(
                  color: AppColors.body,
                  fontFamily: 'monospace',
                  fontSize: 9,
                  letterSpacing: .5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                discipline.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: AppColors.primary, size: 22),
      ],
    ),
  );
}
