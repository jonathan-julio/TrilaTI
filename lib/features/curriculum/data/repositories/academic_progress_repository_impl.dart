import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/academic_progress.dart';
import '../../domain/repositories/academic_progress_repository.dart';

class AcademicProgressRepositoryImpl implements AcademicProgressRepository {
  AcademicProgressRepositoryImpl(this._prefs);

  static const _key = 'academic_course_statuses';
  final SharedPreferences _prefs;

  @override
  Map<String, AcademicStatus> load() {
    final stored = _prefs.getString(_key);
    if (stored == null) return {};
    final decoded = jsonDecode(stored);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Dados acadêmicos inválidos.');
    }
    return decoded.map((name, value) {
      final matches = AcademicStatus.values.where((status) => status.name == value);
      if (matches.isEmpty) {
        throw const FormatException('Situação acadêmica inválida.');
      }
      return MapEntry(name, matches.single);
    });
  }

  @override
  Future<void> save(Map<String, AcademicStatus> statuses) async {
    final data = jsonEncode(statuses.map((name, status) => MapEntry(name, status.name)));
    if (!await _prefs.setString(_key, data)) {
      throw StateError('Não foi possível salvar o currículo acadêmico.');
    }
  }
}
