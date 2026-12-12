import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_ti/core/theme/app_colors.dart';
import 'package:trilha_ti/features/auth/data/datasources/auth_fake_datasource.dart';
import 'package:trilha_ti/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:trilha_ti/features/auth/domain/usecases/login_with_sigaa.dart';
import 'package:trilha_ti/features/curriculum/data/catalog_data_source.dart';
import 'package:trilha_ti/features/curriculum/data/discipline_profile_data_source.dart';
import 'package:trilha_ti/features/curriculum/domain/entities/catalog.dart';
import 'package:trilha_ti/features/curriculum/domain/entities/discipline_profile.dart';
import 'package:trilha_ti/features/curriculum/domain/repositories/catalog_repository.dart';
import 'package:trilha_ti/features/curriculum/domain/repositories/discipline_profile_repository.dart';
import 'package:trilha_ti/features/curriculum/presentation/controllers/discipline_controller.dart';
import 'package:trilha_ti/features/curriculum/presentation/pages/discipline_page.dart';
import 'package:trilha_ti/features/pes/data/datasources/pes_fake_datasource.dart';
import 'package:trilha_ti/features/pes/data/datasources/pes_local_datasource.dart';
import 'package:trilha_ti/features/pes/data/repositories/pes_repository_impl.dart';
import 'package:trilha_ti/features/pes/domain/usecases/has_completed_setup.dart';
import 'package:trilha_ti/features/pes/domain/usecases/save_selected_pes_areas.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('login com SIGAA retorna usuário da API fake', () async {
    final login = LoginWithSigaa(AuthRepositoryImpl(AuthFakeDataSource()));
    final user = await login();
    expect(user.email, 'estudante@ufrn.edu.br');
  });

  test('setup só é concluído após salvar áreas e persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = PesRepositoryImpl(
      PesFakeDataSource(),
      PesLocalDataSource(prefs),
    );

    expect(await HasCompletedSetup(repo)(), isFalse);
    final areas = await repo.getAreas();
    expect(areas, isNotEmpty);
    await SaveSelectedPesAreas(repo)([areas.first.id]);
    expect(await HasCompletedSetup(repo)(), isTrue);
    expect(() => SaveSelectedPesAreas(repo)([]), throwsArgumentError);
  });

  test('catálogo local carrega disciplinas e professores dos assets', () async {
    final catalog = await CatalogDataSource().load();

    expect(catalog.disciplines, isNotEmpty);
    expect(catalog.professors, isNotEmpty);
    expect(
      catalog.professors.any(
        (professor) => professor.name == 'Adelson Dias de Araújo Júnior',
      ),
      isTrue,
    );
    expect(
      catalog.disciplines.any((discipline) => discipline.code == 'IMD0801'),
      isTrue,
    );
    expect(
      catalog.categories.map((category) => category.id),
      containsAll(<String>['dados', 'ia', 'software']),
    );
    expect(
      catalog.disciplines.any(
        (discipline) =>
            discipline.categoryId == 'dados' && discipline.code == 'IMD1151',
      ),
      isTrue,
    );
    expect(
      catalog.disciplines.any(
        (discipline) =>
            discipline.categoryId == 'software' && discipline.code == 'IMD0902',
      ),
      isTrue,
    );
    expect(
      catalog.disciplines.any(
        (discipline) =>
            discipline.categoryId == 'educacao' && discipline.code == 'IMD0522',
      ),
      isTrue,
    );
    for (final category in catalog.categories) {
      expect(
        catalog.disciplines.any(
          (discipline) => discipline.categoryId == category.id,
        ),
        isTrue,
        reason: 'A área ${category.name} deveria ter disciplinas',
      );
    }
    expect(
      catalog.disciplines.any(
        (discipline) =>
            discipline.code == 'IMD0017' &&
            discipline.name == 'Práticas de Leitura e Escrita em Português I',
      ),
      isTrue,
    );
  });

  test(
    'perfis do portal são indexáveis pelo par disciplina e professor',
    () async {
      final profiles = await DisciplineProfileDataSource().load();

      final profile = profiles.firstWhere(
        (item) =>
            item.disciplineId == 'IMD1002' &&
            item.professorId == 'prof_0f20470b3ff421ae',
      );

      expect(profile.media.trailerUrl, isNotNull);
      expect(profile.media.videoUrl, isNotNull);
      expect(profile.media.podcastUrl, isNotNull);
      expect(profile.classifications.inPerson, 100);
      expect(
        profiles.where((item) => item.disciplineId == 'IMD1002').length,
        4,
      );

      final probability = profiles.firstWhere(
        (item) =>
            item.disciplineId == 'IMD0033' &&
            item.professorId == 'prof_d0e528e253b06685',
      );
      expect(probability.summary, contains('vai chover amanhã'));
      expect(probability.portalSyllabus, contains('Variáveis aleatórias'));
      expect(probability.feedbackUrl, startsWith('https://forms.gle/'));

      final catalog = await CatalogDataSource().load();
      final discipline = catalog.disciplines.firstWhere(
        (item) => item.code == 'IMD0033',
      );
      expect(discipline.equivalentDescription, contains('DIM0132'));
      expect(discipline.prerequisiteDescription, contains('IMD1002'));
    },
  );

  testWidgets('labels da disciplina alternam o conteúdo', (tester) async {
    final discipline = Discipline(
      code: 'TEST001',
      name: 'Disciplina de teste',
      hours: 60,
      type: 'OPTATIVA',
      areaId: 'test',
      categoryId: 'test',
      ementa: 'Tópico da ementa',
    );
    final category = CatalogCategory(
      id: 'test',
      name: 'Teste',
      color: Colors.blue,
      icon: Icons.school,
    );
    final controller = DisciplineController(
      discipline: discipline,
      professor: 'Professor não informado',
      category: category,
      catalogRepository: _StaticCatalogRepository(
        Catalog(
          disciplines: [discipline],
          professors: const [],
          areas: const [],
          categories: [category],
        ),
      ),
      profileRepository: const _StaticProfileRepository(),
    );
    Get.put(controller);

    await tester.pumpWidget(GetMaterialApp(home: const DisciplinePage()));
    await tester.pumpAndSettle();

    expect(find.text('Sobre a disciplina'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('discipline-tab-1')));
    await tester.pump();

    expect(find.text('Tópico da ementa'), findsOneWidget);
    expect(find.text('Ementa'), findsNWidgets(2));
    Get.delete<DisciplineController>();
  });

  testWidgets('mídias mostram a capa correspondente antes da reprodução', (
    tester,
  ) async {
    const discipline = Discipline(
      code: 'TEST001',
      name: 'Disciplina de teste',
      hours: 60,
      type: 'OPTATIVA',
      areaId: 'test',
      categoryId: 'test',
    );
    const category = CatalogCategory(
      id: 'test',
      name: 'Teste',
      color: Colors.blue,
      icon: Icons.school,
    );
    final controller = DisciplineController(
      discipline: discipline,
      professor: 'Professor não informado',
      category: category,
      catalogRepository: const _StaticCatalogRepository(
        Catalog(
          disciplines: [discipline],
          professors: [],
          areas: [],
          categories: [category],
        ),
      ),
      profileRepository: const _StaticProfileRepository(),
    );
    Get.put(controller);
    addTearDown(() => Get.delete<DisciplineController>());

    await tester.pumpWidget(GetMaterialApp(home: const DisciplinePage()));
    await tester.pumpAndSettle();
    controller.profile.value = const DisciplineProfile(
      id: 'profile',
      disciplineId: 'TEST001',
      professorId: 'professor',
      portalUrl: 'https://example.com',
      media: DisciplineMedia(
        trailerUrl: 'https://www.youtube.com/watch?v=2yTRHAhQGtE',
        videoUrl: 'https://youtu.be/xAK8Ve3EGmQ',
        podcastUrl: 'https://example.com/audio.mp3',
        thumbnailUrl: 'https://example.com/capa.jpg',
      ),
      classifications: DisciplineClassifications(),
    );
    await tester.pump();

    String headerImageUrl() => tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => image.image)
        .whereType<NetworkImage>()
        .single
        .url;
    IconButton playButton(String label) => tester.widget<IconButton>(
      find.ancestor(
        of: find.byTooltip('Reproduzir $label'),
        matching: find.byType(IconButton),
      ),
    );

    expect(
      headerImageUrl(),
      'https://i.ytimg.com/vi/2yTRHAhQGtE/hqdefault.jpg',
    );
    final cover = find.byKey(const ValueKey('discipline-media-cover'));
    final edge = find.byKey(const ValueKey('discipline-content-edge'));
    final content = find.byKey(const ValueKey('discipline-content'));
    expect(tester.getTopLeft(cover).dy, 0);
    expect(tester.getBottomLeft(edge).dy, tester.getBottomLeft(cover).dy);
    expect(tester.getTopLeft(edge).dy, tester.getBottomLeft(cover).dy - 24);
    expect(tester.getTopLeft(content).dy, tester.getBottomLeft(cover).dy);
    expect(find.byTooltip('Voltar'), findsOneWidget);
    expect(find.byType(YoutubePlayer), findsNothing);
    expect(playButton('Trailer').onPressed, isNotNull);

    await tester.tap(find.text('Vídeo'));
    await tester.pump();
    expect(
      headerImageUrl(),
      'https://i.ytimg.com/vi/xAK8Ve3EGmQ/hqdefault.jpg',
    );
    expect(find.byType(YoutubePlayer), findsNothing);

    await tester.tap(find.text('Podcast'));
    await tester.pump();
    expect(headerImageUrl(), 'https://example.com/capa.jpg');
    expect(controller.selectedMediaVideoId, isNull);
    expect(playButton('Podcast').onPressed, isNotNull);

    controller.profile.value = const DisciplineProfile(
      id: 'outro',
      disciplineId: 'TEST001',
      professorId: 'outro',
      portalUrl: 'https://example.com',
      media: DisciplineMedia(),
      classifications: DisciplineClassifications(),
    );
    await tester.pump();
    expect(playButton('Podcast').onPressed, isNull);
    expect(find.byType(YoutubePlayer), findsNothing);
  });

  test('apenas URLs do YouTube são reconhecidas como vídeos incorporáveis', () {
    const discipline = Discipline(
      code: 'TEST001',
      name: 'Disciplina de teste',
      hours: 60,
      type: 'OPTATIVA',
      areaId: 'test',
      categoryId: 'test',
    );
    const category = CatalogCategory(
      id: 'test',
      name: 'Teste',
      color: Colors.blue,
      icon: Icons.school,
    );
    final controller = DisciplineController(
      discipline: discipline,
      professor: 'Professor não informado',
      category: category,
      catalogRepository: const _StaticCatalogRepository(
        Catalog(disciplines: [], professors: [], areas: [], categories: []),
      ),
      profileRepository: const _StaticProfileRepository(),
    );
    controller.profile.value = const DisciplineProfile(
      id: 'profile',
      disciplineId: 'TEST001',
      professorId: 'professor',
      portalUrl: 'https://example.com',
      media: DisciplineMedia(
        trailerUrl: 'https://www.youtube.com/embed/2yTRHAhQGtE',
        videoUrl: 'https://example.com/watch?v=2yTRHAhQGtE',
        podcastUrl: 'https://notyoutube.com/embed/2yTRHAhQGtE',
      ),
      classifications: DisciplineClassifications(),
    );
    expect(controller.selectedMediaVideoId, '2yTRHAhQGtE');
    controller.selectMedia(DisciplineMediaType.video);
    expect(controller.selectedMediaVideoId, isNull);
    controller.selectMedia(DisciplineMediaType.podcast);
    expect(controller.selectedMediaVideoId, isNull);
  });

  testWidgets('perfil mostra barras proporcionais com altura visível', (
    tester,
  ) async {
    const discipline = Discipline(
      code: 'TEST001',
      name: 'Disciplina de teste',
      hours: 60,
      type: 'OPTATIVA',
      areaId: 'test',
      categoryId: 'test',
    );
    const category = CatalogCategory(
      id: 'test',
      name: 'Teste',
      color: Colors.blue,
      icon: Icons.school,
    );
    final controller = DisciplineController(
      discipline: discipline,
      professor: 'Professor não informado',
      category: category,
      catalogRepository: const _StaticCatalogRepository(
        Catalog(
          disciplines: [discipline],
          professors: [],
          areas: [],
          categories: [category],
        ),
      ),
      profileRepository: const _StaticProfileRepository(),
    );
    Get.put(controller);
    addTearDown(() => Get.delete<DisciplineController>());

    await tester.pumpWidget(GetMaterialApp(home: const DisciplinePage()));
    await tester.pumpAndSettle();
    controller.profile.value = const DisciplineProfile(
      id: 'profile',
      disciplineId: 'TEST001',
      professorId: 'professor',
      portalUrl: 'https://example.com',
      media: DisciplineMedia(),
      classifications: DisciplineClassifications(
        classicalMethodology: 80,
        activeMethodology: 20,
        examsAssessment: 0,
        activitiesAssessment: 100,
      ),
    );
    controller.selectTab(2);
    await tester.pumpAndSettle();

    Finder barFor(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Column &&
            widget.children.any(
              (child) => child is Text && child.data == title,
            ),
      ),
    );
    Finder colorIn(Finder parent, Color color) => find.descendant(
      of: parent,
      matching: find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == color,
      ),
    );

    final methodology = barFor('Metodologias');
    final blue = tester.getSize(colorIn(methodology, AppColors.primary));
    final orange = tester.getSize(
      colorIn(methodology, const Color(0xFFFFB31A)),
    );
    final divider = tester.getSize(colorIn(methodology, Colors.white));
    expect(blue.height, 14);
    expect(orange.height, 14);
    expect(divider, const Size(4, 14));
    expect(blue.width / (blue.width + orange.width), closeTo(0.8, 0.001));

    final assessment = barFor('Avaliação');
    expect(colorIn(assessment, AppColors.primary), findsNothing);
    expect(colorIn(assessment, Colors.white), findsNothing);
    final fullOrange = tester.getSize(
      colorIn(assessment, const Color(0xFFFFB31A)),
    );
    expect(fullOrange.height, 14);
    expect(fullOrange.width, closeTo(blue.width + orange.width + 4, 0.01));
  });

  testWidgets('ver equivalentes abre o modal de disciplinas equivalentes', (
    tester,
  ) async {
    final discipline = Discipline(
      code: 'TEST001',
      name: 'Disciplina de teste',
      hours: 60,
      type: 'OPTATIVA',
      areaId: 'test',
      categoryId: 'test',
      ementa: 'Tópico da ementa',
      equivalentCodes: ['EQ001'],
    );
    final equivalent = Discipline(
      code: 'EQ001',
      name: 'Disciplina equivalente',
      hours: 60,
      type: 'OPTATIVA',
      areaId: 'test',
      categoryId: 'test',
    );
    final category = CatalogCategory(
      id: 'test',
      name: 'Teste',
      color: Colors.blue,
      icon: Icons.school,
    );
    final controller = DisciplineController(
      discipline: discipline,
      professor: 'Professor não informado',
      category: category,
      catalogRepository: _StaticCatalogRepository(
        Catalog(
          disciplines: [discipline, equivalent],
          professors: const [],
          areas: const [],
          categories: [category],
        ),
      ),
      profileRepository: const _StaticProfileRepository(),
    );
    Get.put(controller);

    await tester.pumpWidget(GetMaterialApp(home: const DisciplinePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver equivalentes'));
    await tester.pumpAndSettle();

    expect(find.text('Disciplinas equivalentes'), findsOneWidget);
    expect(find.text('EQ001 · 60h'), findsOneWidget);
    expect(find.text('Disciplina equivalente'), findsOneWidget);
    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    Get.delete<DisciplineController>();
  });
}

class _StaticCatalogRepository implements CatalogRepository {
  const _StaticCatalogRepository(this.catalog);

  final Catalog catalog;

  @override
  Future<Catalog> load() async => catalog;
}

class _StaticProfileRepository implements DisciplineProfileRepository {
  const _StaticProfileRepository();

  @override
  Future<List<DisciplineProfile>> load() async => const [];
}
