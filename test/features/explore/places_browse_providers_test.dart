import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/place.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/places_browse_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _item(String id, String name) => {
  'id': id,
  'slug': id,
  'name': name,
  'category': 'wisata',
  'type': 'bahari',
  'lat': 0,
  'lng': 0,
  'short_description': name,
  'images': <Object>[],
  'sources': <Object>[],
  'related': <Object>[],
};

class _PlacesApi extends Interceptor {
  _PlacesApi();

  Duration delay = Duration.zero;
  var failNext = false;
  var failLoadMore = false;
  var emptyFirst = false;
  var emptyMore = false;
  var overlapMore = false;
  var listCalls = 0;
  String? lastType;
  String? lastQ;
  String? lastBefore;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path.contains('/api/v1/places') &&
        !options.path.contains('/regions')) {
      listCalls++;
      lastType = options.queryParameters['type'] as String?;
      lastQ = options.queryParameters['q'] as String?;
      lastBefore = options.queryParameters['before'] as String?;
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      if (failNext || (failLoadMore && lastBefore != null)) {
        failNext = false;
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          ),
        );
        return;
      }
      final before = lastBefore;
      if (before == null) {
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: {
              'data': {
                'items': emptyFirst
                    ? <Object>[]
                    : [_item('p1', 'Pantai Temajuk')],
                'next_cursor': emptyFirst ? 'c1' : 'c1',
              },
            },
          ),
        );
        return;
      }
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: {
            'data': {
              'items': emptyMore
                  ? <Object>[]
                  : overlapMore
                  ? [_item('p1', 'Pantai Temajuk')]
                  : [_item('p2', 'Istana Alwatzikoebillah')],
              'next_cursor': null,
            },
          },
        ),
      );
      return;
    }
    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        data: {
          'data': {'items': <Object>[]},
        },
      ),
    );
  }
}

ProviderContainer _container(_PlacesApi api) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [dioProvider.overrideWithValue(Dio()..interceptors.add(api))],
  );
  addTearDown(container.dispose);
  return container;
}

const _query = PlacesBrowseQuery(category: PlaceCategory.wisata);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  test('PlacesBrowseQuery equality dan hashCode', () {
    const a = PlacesBrowseQuery(
      category: PlaceCategory.wisata,
      type: PlaceType.bahari,
      q: 'pantai',
    );
    const b = PlacesBrowseQuery(
      category: PlaceCategory.wisata,
      type: PlaceType.bahari,
      q: 'pantai',
    );
    const c = PlacesBrowseQuery(category: PlaceCategory.kuliner);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
    expect(a == Object(), isFalse);
  });

  test('PlacesBrowseState copyWith menahan atau ganti field', () {
    const place = Place(
      id: 'p1',
      slug: 'p1',
      name: 'Pantai',
      category: PlaceCategory.wisata,
      type: PlaceType.bahari,
      lat: 0,
      lng: 0,
      shortDescription: 'x',
      images: [],
      hours: null,
      contact: null,
      related: [],
      sources: [],
    );
    const base = PlacesBrowseState(items: [], nextCursor: 'c1', hasMore: true);
    final next = base.copyWith(
      items: const [place],
      nextCursor: 'c2',
      hasMore: false,
      isLoadingMore: true,
      loadMoreFailed: true,
    );
    expect(next.items, [place]);
    expect(next.nextCursor, 'c2');
    expect(next.hasMore, isFalse);
    expect(next.isLoadingMore, isTrue);
    expect(next.loadMoreFailed, isTrue);
    expect(base.copyWith().nextCursor, 'c1');
    expect(base.copyWith(clearCursor: true).nextCursor, isNull);
  });

  test('build kirim type dan q; cursor tanpa item = hasMore false', () async {
    final api = _PlacesApi()..emptyFirst = true;
    final container = _container(api);
    const query = PlacesBrowseQuery(
      category: PlaceCategory.wisata,
      type: PlaceType.bahari,
      q: 'pantai',
    );
    final sub = container.listen(placesBrowseProvider(query), (_, _) {});
    addTearDown(sub.close);
    final state = await container.read(placesBrowseProvider(query).future);
    expect(api.lastType, 'bahari');
    expect(api.lastQ, 'pantai');
    expect(state.items, isEmpty);
    expect(state.hasMore, isFalse);
  });

  test('loadMore gabung halaman, overlap, kosong, dan gagal', () async {
    final api = _PlacesApi();
    final container = _container(api);
    final sub = container.listen(placesBrowseProvider(_query), (_, _) {});
    addTearDown(sub.close);
    await container.read(placesBrowseProvider(_query).future);

    await container.read(placesBrowseProvider(_query).notifier).loadMore();
    var state = container.read(placesBrowseProvider(_query)).value!;
    expect(state.items.map((p) => p.id), ['p1', 'p2']);
    expect(state.hasMore, isFalse);

    await container.read(placesBrowseProvider(_query).notifier).loadMore();
    expect(api.listCalls, 2);

    final apiOverlap = _PlacesApi()..overlapMore = true;
    final c2 = _container(apiOverlap);
    final s2 = c2.listen(placesBrowseProvider(_query), (_, _) {});
    addTearDown(s2.close);
    await c2.read(placesBrowseProvider(_query).future);
    await c2.read(placesBrowseProvider(_query).notifier).loadMore();
    state = c2.read(placesBrowseProvider(_query)).value!;
    expect(state.items.map((p) => p.id), ['p1']);
    expect(state.hasMore, isFalse);

    final apiEmpty = _PlacesApi()..emptyMore = true;
    final c3 = _container(apiEmpty);
    final s3 = c3.listen(placesBrowseProvider(_query), (_, _) {});
    addTearDown(s3.close);
    await c3.read(placesBrowseProvider(_query).future);
    await c3.read(placesBrowseProvider(_query).notifier).loadMore();
    state = c3.read(placesBrowseProvider(_query)).value!;
    expect(state.items.map((p) => p.id), ['p1']);
    expect(state.hasMore, isFalse);

    final apiFail = _PlacesApi()..failLoadMore = true;
    final c4 = _container(apiFail);
    final s4 = c4.listen(placesBrowseProvider(_query), (_, _) {});
    addTearDown(s4.close);
    await c4.read(placesBrowseProvider(_query).future);
    await c4.read(placesBrowseProvider(_query).notifier).loadMore();
    state = c4.read(placesBrowseProvider(_query)).value!;
    expect(state.loadMoreFailed, isTrue);
    expect(state.items.map((p) => p.id), ['p1']);
  });

  test('loadMore no-op saat loading atau sedang muat lagi', () async {
    final api = _PlacesApi()..delay = const Duration(milliseconds: 40);
    final container = _container(api);
    final sub = container.listen(placesBrowseProvider(_query), (_, _) {});
    addTearDown(sub.close);
    final loading = container.read(placesBrowseProvider(_query).notifier);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await loading.loadMore();
    expect(api.listCalls, 1);
    await container.read(placesBrowseProvider(_query).future);

    api.delay = const Duration(milliseconds: 40);
    final first = loading.loadMore();
    await loading.loadMore();
    await first;
    expect(container.read(placesBrowseProvider(_query)).value!.items.length, 2);
  });

  test(
    'reload keepItems gagal menahan daftar; tanpa keepItems error',
    () async {
      final api = _PlacesApi();
      final container = _container(api);
      final sub = container.listen(placesBrowseProvider(_query), (_, _) {});
      addTearDown(sub.close);
      await container.read(placesBrowseProvider(_query).future);
      final notifier = container.read(placesBrowseProvider(_query).notifier);

      api.failNext = true;
      expect(await notifier.reload(keepItems: true), isFalse);
      expect(container.read(placesBrowseProvider(_query)).hasValue, isTrue);

      api.failNext = true;
      expect(await notifier.reload(), isFalse);
      expect(container.read(placesBrowseProvider(_query)).hasError, isTrue);

      expect(await notifier.reload(), isTrue);
      expect(container.read(placesBrowseProvider(_query)).hasValue, isTrue);
    },
  );

  test('reload dan loadMore setelah dispose tidak menulis state', () async {
    final api = _PlacesApi();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [dioProvider.overrideWithValue(Dio()..interceptors.add(api))],
    );
    final sub = container.listen(placesBrowseProvider(_query), (_, _) {});
    await container.read(placesBrowseProvider(_query).future);
    final notifier = container.read(placesBrowseProvider(_query).notifier);

    api.delay = const Duration(milliseconds: 40);
    final reload = notifier.reload();
    sub.close();
    container.dispose();
    expect(await reload, isTrue);

    final api2 = _PlacesApi();
    final c2 = ProviderContainer(
      retry: (_, _) => null,
      overrides: [dioProvider.overrideWithValue(Dio()..interceptors.add(api2))],
    );
    final s2 = c2.listen(placesBrowseProvider(_query), (_, _) {});
    await c2.read(placesBrowseProvider(_query).future);
    final n2 = c2.read(placesBrowseProvider(_query).notifier);
    api2.delay = const Duration(milliseconds: 40);
    final more = n2.loadMore();
    s2.close();
    c2.dispose();
    await more;

    final api3 = _PlacesApi()..failLoadMore = true;
    final c3 = ProviderContainer(
      retry: (_, _) => null,
      overrides: [dioProvider.overrideWithValue(Dio()..interceptors.add(api3))],
    );
    final s3 = c3.listen(placesBrowseProvider(_query), (_, _) {});
    await c3.read(placesBrowseProvider(_query).future);
    final n3 = c3.read(placesBrowseProvider(_query).notifier);
    api3.delay = const Duration(milliseconds: 40);
    final moreFail = n3.loadMore();
    s3.close();
    c3.dispose();
    await moreFail;
  });
}
