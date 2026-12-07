import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    // Every test starts with an empty store.
    SharedPreferences.setMockInitialValues({});
  });

  test('an empty store gives the defaults', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    // The seed is created on first read, then stays the same.
    final seed = store.seed;
    expect(seed, isNotEmpty);
    expect(store.seed, seed);
  });

  test('saved values are read back by a second store', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setDarkMode(true);
    await first.setPageSize(50);
    await first.setNationalities(['gb', 'fr']);
    await first.setSeed('my-seed');

    // A brand new store built from getInstance(), like after a restart.
    final second = SettingsStore(await SharedPreferences.getInstance());

    expect(second.darkMode, true);
    expect(second.pageSize, 50);
    expect(second.nationalities, ['gb', 'fr']);
    expect(second.seed, 'my-seed');
  });
}