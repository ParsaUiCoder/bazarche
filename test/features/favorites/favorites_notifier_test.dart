import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_app/core/storage/preferences_provider.dart';
import 'package:shop_app/features/favorites/presentation/providers/favorites_providers.dart';

ProviderContainer _make(SharedPreferences prefs) {
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('toggle adds then removes', () {
    final c = _make(prefs);
    final n = c.read(favoritesProvider.notifier);

    n.toggle(3);
    expect(c.read(isFavoriteProvider(3)), isTrue);

    n.toggle(3);
    expect(c.read(isFavoriteProvider(3)), isFalse);
  });

  test('favorites survive a restart', () {
    _make(prefs).read(favoritesProvider.notifier).toggle(7);

    expect(_make(prefs).read(favoritesProvider), {7});
  });
}