import 'package:shared_preferences/shared_preferences.dart';

class PesLocalDataSource {
  const PesLocalDataSource(this._prefs);

  static const _key = 'selected_pes_area_ids';
  static const emphasisKey = 'selected_bti_emphasis';

  final SharedPreferences _prefs;

  List<String>? getSelectedAreaIds() => _prefs.getStringList(_key);

  Future<void> saveSelectedAreaIds(List<String> ids) async {
    if (!await _prefs.setStringList(_key, ids)) {
      throw StateError('Não foi possível salvar a escolha.');
    }
  }

  String? getSelectedEmphasis() => _prefs.getString(emphasisKey);
  Future<void> saveSelectedEmphasis(String id) =>
      _prefs.setString(emphasisKey, id);
}
