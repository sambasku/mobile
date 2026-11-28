import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/state/local_form_draft_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LocalFormDraftStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = LocalFormDraftStore(
      prefs: await SharedPreferences.getInstance(),
    );
    await store.clearAll();
  });

  test('save lalu load mengembalikan payload (disk)', () async {
    const key = 'acara:create';
    await store.save(key, {'name': 'pasar malam'});

    store.clearMemoryOnly();
    final loaded = await store.load(key);
    expect(loaded?['name'], 'pasar malam');
  });

  test('peek baca cache sesi setelah save', () async {
    const key = 'wisata:create:new';
    await store.save(key, {'step': 1});
    expect(store.peek(key)?['step'], 1);
  });

  test('remove mengosongkan memori dan disk', () async {
    const key = 'kuliner:cuisine';
    await store.save(key, {'name': 'bubur'});
    await store.remove(key);

    store.clearMemoryOnly();
    expect(await store.load(key), isNull);
    expect(store.peek(key), isNull);
  });

  test('payload rusak dihapus saat load', () async {
    const key = 'usaha:create:new';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '${LocalFormDraftStore.keyPrefix}$key',
      'bukan-json',
    );

    expect(await store.load(key), isNull);
    expect(prefs.getString('${LocalFormDraftStore.keyPrefix}$key'), isNull);
  });

  test('clearAll menghapus semua key prefix', () async {
    await store.save('a', {'x': 1});
    await store.save('b', {'y': 2});
    await store.clearAll();
    store.clearMemoryOnly();
    expect(await store.load('a'), isNull);
    expect(await store.load('b'), isNull);
  });

  test('draftKeyFromPrefsKey memotong prefix', () {
    expect(
      LocalFormDraftStore.draftKeyFromPrefsKey(
        '${LocalFormDraftStore.keyPrefix}wisata:create:new',
      ),
      'wisata:create:new',
    );
    expect(LocalFormDraftStore.draftKeyFromPrefsKey('other'), isNull);
  });
}
