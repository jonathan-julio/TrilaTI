import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trilha_ti/features/curriculum/data/repositories/academic_progress_repository_impl.dart';
import 'package:trilha_ti/features/curriculum/domain/entities/academic_progress.dart';
import 'package:trilha_ti/features/curriculum/domain/entities/catalog.dart';
import 'package:trilha_ti/features/curriculum/domain/entities/emphasis.dart';
import 'package:trilha_ti/features/curriculum/domain/repositories/academic_progress_repository.dart';
import 'package:trilha_ti/features/curriculum/domain/repositories/catalog_repository.dart';
import 'package:trilha_ti/features/home/presentation/controllers/home_controller.dart';
import 'package:trilha_ti/features/home/presentation/pages/home_page.dart';
import 'package:trilha_ti/features/pes/data/datasources/pes_fake_datasource.dart';
import 'package:trilha_ti/features/pes/data/datasources/pes_local_datasource.dart';
import 'package:trilha_ti/features/pes/data/repositories/pes_repository_impl.dart';
import 'package:trilha_ti/features/pes/domain/entities/pes_area.dart';
import 'package:trilha_ti/features/pes/domain/repositories/pes_repository.dart';
import 'package:trilha_ti/features/pes/domain/usecases/save_selected_pes_areas.dart';
import 'package:trilha_ti/features/pes/domain/usecases/get_pes_areas.dart';

class _CatalogRepository implements CatalogRepository {
  @override
  Future<Catalog> load() async =>
      const Catalog(disciplines: [], professors: [], areas: [], categories: []);
}

class _FailingPesRepository implements PesRepository {
  @override
  Future<List<PesArea>> getAreas() async => [];

  @override
  Future<List<String>?> getSelectedAreaIds() async => ['bti'];

  @override
  Future<void> saveSelectedAreaIds(List<String> ids) async {
    throw StateError('Falha ao salvar');
  }
}

class _FailingProgressRepository implements AcademicProgressRepository {
  @override
  Map<String, AcademicStatus> load() => {};

  @override
  Future<void> save(Map<String, AcademicStatus> statuses) async {
    throw StateError('Falha ao salvar');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() => Get.reset());

  testWidgets('painel cancela ou confirma a troca e atualiza a trilha', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'selected_pes_area_ids': ['es'],
    });
    final prefs = await SharedPreferences.getInstance();
    Get.put<SharedPreferences>(prefs);
    Get.put(
      SaveSelectedPesAreas(
        PesRepositoryImpl(PesFakeDataSource(), PesLocalDataSource(prefs)),
      ),
    );
    final controller = Get.put(
      HomeController(
        _CatalogRepository(),
        AcademicProgressRepositoryImpl(prefs),
      ),
    );

    await tester.pumpWidget(const GetMaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    expect(controller.emphasis.value.id, 'es');

    await tester.tap(find.text('Meu painel'));
    await tester.pumpAndSettle();
    expect(find.text('Engenharia de Software'), findsOneWidget);
    await tester.tap(find.text('Trocar'));
    await tester.pumpAndSettle();
    expect(find.text('ATUAL'), findsOneWidget);
    await tester.tap(find.text('Ciência da Computação'));
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(controller.emphasis.value.id, 'es');
    expect(prefs.getStringList('selected_pes_area_ids'), ['es']);

    await tester.tap(find.text('Trocar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ciência da Computação'));
    await tester.tap(find.text('Confirmar troca'));
    await tester.pumpAndSettle();
    expect(find.text('Ciência da Computação'), findsOneWidget);
    expect(prefs.getStringList('selected_pes_area_ids'), ['cc']);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('ÊNFASE EM CIÊNCIA DA COMPUTAÇÃO'), findsOneWidget);

    final restored = HomeController(
      _CatalogRepository(),
      AcademicProgressRepositoryImpl(prefs),
    );
    restored.onInit();
    expect(restored.emphasis.value.id, 'cc');
    restored.onClose();
  });

  testWidgets('erro ao salvar mantém a escolha e permite tentar novamente', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'selected_pes_area_ids': ['bti'],
    });
    final prefs = await SharedPreferences.getInstance();
    Get.put<SharedPreferences>(prefs);
    Get.put(SaveSelectedPesAreas(_FailingPesRepository()));
    final controller = Get.put(
      HomeController(
        _CatalogRepository(),
        AcademicProgressRepositoryImpl(prefs),
      ),
    );

    await tester.pumpWidget(const GetMaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu painel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trocar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ciência da Computação'));
    await tester.tap(find.text('Confirmar troca'));
    await tester.pumpAndSettle();

    expect(
      find.text('Não foi possível salvar a escolha. Tente novamente.'),
      findsOneWidget,
    );
    expect(find.text('Confirmar troca'), findsOneWidget);
    expect(controller.emphasis.value.id, 'bti');
    expect(prefs.getStringList('selected_pes_area_ids'), ['bti']);
  });

  testWidgets(
    'currículo salva situações e atualiza o progresso nas duas abas',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'selected_pes_area_ids': ['bti'],
      });
      final prefs = await SharedPreferences.getInstance();
      Get.put<SharedPreferences>(prefs);
      Get.put(
        SaveSelectedPesAreas(
          PesRepositoryImpl(PesFakeDataSource(), PesLocalDataSource(prefs)),
        ),
      );
      final controller = Get.put(
        HomeController(
          _CatalogRepository(),
          AcademicProgressRepositoryImpl(prefs),
        ),
      );
      await tester.pumpWidget(const GetMaterialApp(home: HomePage()));
      await tester.pumpAndSettle();
      final initial = AcademicProgress(controller.emphasis.value, {});
      expect(initial.total, 22);
      expect(find.text('0%'), findsOneWidget);

      await tester.tap(find.text('Meu painel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preencher currículo acadêmico'));
      await tester.pumpAndSettle();
      const first = 'Práticas de Leitura e Escrita em Português I';
      const second = 'Pensamento Computacional';
      final firstDropdown = find.byKey(
        const ValueKey('academic-status-$first'),
      );
      final secondDropdown = find.byKey(
        const ValueKey('academic-status-$second'),
      );
      await tester.tap(firstDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Concluída').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(secondDropdown);
      await tester.tap(secondDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Matriculada').last);
      await tester.pumpAndSettle();

      expect(controller.academicStatuses[first], AcademicStatus.completed);
      expect(controller.academicStatuses[second], AcademicStatus.enrolled);
      final updated = AcademicProgress(
        controller.emphasis.value,
        controller.academicStatuses,
      );
      expect(updated.total, initial.total);
      expect(updated.completed, 1);
      expect(updated.enrolled, 1);
      expect(updated.percentage, 5);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.text('${updated.percentage}% · 1/${updated.total}'),
        findsOneWidget,
      );
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('${updated.percentage}%'), findsOneWidget);
      expect(
        find.text(
          '1 de ${updated.total} disciplinas concluídas • 1 matriculadas',
        ),
        findsOneWidget,
      );

      await controller.changeEmphasis(emphasisById('cc'));
      final changed = AcademicProgress(
        controller.emphasis.value,
        controller.academicStatuses,
      );
      expect(changed.completed, 1);
      expect(changed.enrolled, 1);
      final restored = HomeController(
        _CatalogRepository(),
        AcademicProgressRepositoryImpl(prefs),
      );
      restored.onInit();
      expect(restored.academicStatuses[first], AcademicStatus.completed);
      expect(restored.academicStatuses[second], AcademicStatus.enrolled);
      await controller.updateAcademicStatus(first, null);
      expect(AcademicProgressRepositoryImpl(prefs).load()[first], isNull);
      restored.onClose();
    },
  );

  test('vagas genéricas e matrículas não contam como concluídas', () {
    final progress = AcademicProgress(emphasisById('bti'), {
      'Componente Curricular Optativo': AcademicStatus.completed,
      'Pensamento Computacional': AcademicStatus.enrolled,
    });
    expect(progress.total, 22);
    expect(progress.completed, 0);
    expect(progress.enrolled, 1);
    expect(progress.percentage, 0);
  });

  test('falha ao salvar não altera o status exibido', () async {
    SharedPreferences.setMockInitialValues({
      'selected_pes_area_ids': ['bti'],
    });
    Get.put<SharedPreferences>(await SharedPreferences.getInstance());
    final controller = HomeController(
      _CatalogRepository(),
      _FailingProgressRepository(),
    );
    controller.onInit();
    await expectLater(
      controller.updateAcademicStatus(
        'Pensamento Computacional',
        AcademicStatus.completed,
      ),
      throwsStateError,
    );
    expect(controller.academicStatuses, isEmpty);
    expect(controller.isSavingProgress.value, isFalse);
    controller.onClose();
  });

  testWidgets('PES lista disciplinas, salva situações e restaura os dados', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'selected_pes_area_ids': ['bti'],
    });
    final prefs = await SharedPreferences.getInstance();
    Get.put<SharedPreferences>(prefs);
    final repository = PesRepositoryImpl(
      PesFakeDataSource(),
      PesLocalDataSource(prefs),
    );
    Get.put(GetPesAreas(repository));
    final controller = Get.put(
      HomeController(
        _CatalogRepository(),
        AcademicProgressRepositoryImpl(prefs),
      ),
    );
    await tester.pumpWidget(const GetMaterialApp(home: HomePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meu painel'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Preencher currículo dos PES'));
    await tester.tap(find.text('Preencher currículo dos PES'));
    await tester.pumpAndSettle();
    expect(find.text('Jogos Digitais'), findsOneWidget);
    expect(find.text('Internet das Coisas'), findsOneWidget);
    expect(find.text('18 disciplinas'), findsOneWidget);
    expect(find.text('22 disciplinas'), findsOneWidget);

    await tester.tap(find.text('Jogos Digitais'));
    await tester.pumpAndSettle();
    expect(find.text('IMD0801 • 60h • Obrigatória'), findsOneWidget);
    expect(find.text('IMD0802 • 60h • Optativa'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pes-status-IMD0801')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Concluída').last);
    await tester.pumpAndSettle();
    expect(
      controller.academicStatuses['pes:IMD0801'],
      AcademicStatus.completed,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Internet das Coisas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pes-status-IMD0902')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matriculada').last);
    await tester.pumpAndSettle();
    expect(controller.academicStatuses['pes:IMD0902'], AcademicStatus.enrolled);

    final restored = AcademicProgressRepositoryImpl(prefs).load();
    expect(restored['pes:IMD0801'], AcademicStatus.completed);
    expect(restored['pes:IMD0902'], AcademicStatus.enrolled);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jogos Digitais'));
    await tester.pumpAndSettle();
    expect(find.text('Concluída'), findsOneWidget);
  });

  test(
    'PES compartilha status pelo código e com disciplinas da graduação',
    () async {
      SharedPreferences.setMockInitialValues({
        'selected_pes_area_ids': ['bti'],
      });
      final prefs = await SharedPreferences.getInstance();
      Get.put<SharedPreferences>(prefs);
      final controller = HomeController(
        _CatalogRepository(),
        AcademicProgressRepositoryImpl(prefs),
      );
      controller.onInit();
      const shared = PesDiscipline(
        code: 'IMD1004',
        name: 'Outro nome para a disciplina',
        hours: 60,
        type: 'OPTATIVA',
      );
      await controller.updatePesStatus(shared, AcademicStatus.completed);
      expect(
        controller.academicStatuses['Pensamento Computacional'],
        AcademicStatus.completed,
      );
      expect(
        AcademicProgress(
          controller.emphasis.value,
          controller.academicStatuses,
        ).completed,
        1,
      );
      const sameCode = PesDiscipline(
        code: 'IMD0801',
        name: 'Nome em outra grade',
        hours: 60,
        type: 'OPTATIVA',
      );
      const sameCodeOtherArea = PesDiscipline(
        code: 'IMD0801',
        name: 'Projeto de Interfaces de Usuário',
        hours: 60,
        type: 'OBRIGATORIA',
      );
      await controller.updatePesStatus(sameCode, AcademicStatus.enrolled);
      expect(
        controller.academicStatuses[controller.pesStatusKey(sameCodeOtherArea)],
        AcademicStatus.enrolled,
      );
      controller.onClose();
    },
  );

  test(
    'dados inválidos impedem gravação em vez de apagar o histórico',
    () async {
      SharedPreferences.setMockInitialValues({
        'selected_pes_area_ids': ['bti'],
        'academic_course_statuses': 'inválido',
      });
      final prefs = await SharedPreferences.getInstance();
      Get.put<SharedPreferences>(prefs);
      final controller = HomeController(
        _CatalogRepository(),
        AcademicProgressRepositoryImpl(prefs),
      );
      controller.onInit();
      expect(controller.progressError.value, isNotNull);
      await expectLater(
        controller.updateAcademicStatus(
          'Pensamento Computacional',
          AcademicStatus.completed,
        ),
        throwsStateError,
      );
      expect(prefs.getString('academic_course_statuses'), 'inválido');
      controller.onClose();
    },
  );
}
