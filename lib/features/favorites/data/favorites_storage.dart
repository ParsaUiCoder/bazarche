import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  const FavoritesStorage(this._prefs);

  static const _key = 'favorite_ids_v1';

  final SharedPreferences _prefs;

  Set<int> load() {
    final raw = _prefs.getStringList(_key) ?? const <String>[];
    return raw.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> save(Set<int> ids) =>
      _prefs.setStringList(_key, ids.map((e) => e.toString()).toList());
}