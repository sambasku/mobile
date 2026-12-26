import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/place.dart';
import 'package:sambasku_mobile/features/explore/explore_router.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/explore_category_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/explore_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/place_contribute_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/place_list_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/places_browse_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_delegates.dart';

class _Auth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, userId: 'u1');
}

class _PlacesApi extends Interceptor {
  _PlacesApi({this.delay = const Duration(milliseconds: 30)});

  final Duration delay;
  var listCalls = 0;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path.contains('/api/v1/places') &&
        !options.path.contains('/regions')) {
      listCalls++;
      await Future<void>.delayed(delay);
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          statusCode: 200,
          data: {
            'data': {
              'items': [
                {
                  'id': 'p1',
                  'slug': 'pantai-temajuk',
                  'name': 'Pantai Temajuk',
                  'category': 'wisata',
                  'type': 'bahari',
                  'lat': 0,
                  'lng': 0,
                  'short_description': 'Pantai',
                  'images': <Object>[],
                  'sources': <Object>[],
                  'related': <Object>[],
                },
              ],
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

Future<(GoRouter, _PlacesApi, ProviderContainer)> _pump(
  WidgetTester tester,
) async {
  SharedPreferences.setMockInitialValues({});
  final api = _PlacesApi();
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(_Auth.new),
      dioProvider.overrideWithValue(Dio()..interceptors.add(api)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(authStatusProvider.future);

  final router = GoRouter(
    initialLocation: '/explore/wisata',
    routes: [
      GoRoute(
        path: '/explore/:id',
        builder: (_, state) =>
            ExploreCategoryPage(categoryId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: ExploreRouter.placeContribute.path,
        builder: (_, _) =>
            const PlaceContributePage(mode: PlaceContributeMode.create),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: appLocalizationDelegates,
        locale: appTestLocale,
        supportedLocales: appTestSupportedLocales,
        routerConfig: router,
        builder: (context, child) => FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: FToaster(child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (router, api, container);
}

void main() {
  testWidgets(
    'back dari usulkan wisata: daftar tampil lagi, skeleton tidak tertahan',
    (tester) async {
      final (router, api, container) = await _pump(tester);

      expect(find.text('Pantai Temajuk'), findsOneWidget);
      expect(find.byType(PlaceListPage), findsOneWidget);
      final callsAfterLoad = api.listCalls;
      expect(callsAfterLoad, greaterThan(0));

      router.push(ExploreRouter.placeContribute.path);
      await tester.pumpAndSettle();
      expect(find.byType(PlaceContributePage), findsOneWidget);

      const query = PlacesBrowseQuery(category: PlaceCategory.wisata);
      expect(
        container.read(placesBrowseProvider(query)).hasValue,
        isTrue,
        reason: 'daftar harus tetap punya data saat form usulan terbuka',
      );

      router.pop();
      await tester.pump();

      final async = container.read(placesBrowseProvider(query));
      expect(find.byType(PlaceListPage), findsOneWidget);
      expect(
        find.text('Pantai Temajuk'),
        findsOneWidget,
        reason:
            'setelah back async=$async listCalls=${api.listCalls} '
            '(sebelum usul=$callsAfterLoad)',
      );
      expect(find.byType(GridView), findsNothing);
    },
  );

  testWidgets(
    'usul dibuka saat daftar masih loading: setelah back data tampil',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final api = _PlacesApi(delay: const Duration(milliseconds: 800));
      final container = ProviderContainer(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          dioProvider.overrideWithValue(Dio()..interceptors.add(api)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStatusProvider.future);

      final router = GoRouter(
        initialLocation: '/explore/wisata',
        routes: [
          GoRoute(
            path: '/explore/:id',
            builder: (_, state) =>
                ExploreCategoryPage(categoryId: state.pathParameters['id'] ?? ''),
          ),
          GoRoute(
            path: ExploreRouter.placeContribute.path,
            builder: (_, _) =>
                const PlaceContributePage(mode: PlaceContributeMode.create),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationDelegates,
            locale: appTestLocale,
            supportedLocales: appTestSupportedLocales,
            routerConfig: router,
            builder: (context, child) => FTheme(
              data: foruiPalettes['zinc']!.light.touch,
              child: FToaster(child: child!),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(PlaceListPage), findsOneWidget);
      expect(find.text('Pantai Temajuk'), findsNothing);

      router.push(ExploreRouter.placeContribute.path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(PlaceContributePage), findsOneWidget);

      const query = PlacesBrowseQuery(category: PlaceCategory.wisata);
      final during = container.read(placesBrowseProvider(query));

      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      final async = container.read(placesBrowseProvider(query));
      expect(
        find.text('Pantai Temajuk'),
        findsOneWidget,
        reason: 'during=$during after=$async listCalls=${api.listCalls}',
      );
    },
  );

  testWidgets(
    'alur hub eksplorasi → wisata → usul → back: daftar tidak tertahan skeleton',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final api = _PlacesApi();
      final container = ProviderContainer(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          dioProvider.overrideWithValue(Dio()..interceptors.add(api)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStatusProvider.future);

      final rootKey = GlobalKey<NavigatorState>();
      final router = GoRouter(
        navigatorKey: rootKey,
        initialLocation: '/explore',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) {
              final obscured = rootKey.currentState?.canPop() ?? false;
              return TickerMode(
                enabled: !obscured,
                child: navigationShell,
              );
            },
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/explore',
                    builder: (_, _) => const ExplorePage(
                      mapHeroOverride: SizedBox(height: 140),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/explore/:id',
            builder: (_, state) => ExploreCategoryPage(
              categoryId: state.pathParameters['id'] ?? '',
            ),
          ),
          GoRoute(
            path: ExploreRouter.placeContribute.path,
            builder: (_, _) =>
                const PlaceContributePage(mode: PlaceContributeMode.create),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationDelegates,
            locale: appTestLocale,
            supportedLocales: appTestSupportedLocales,
            routerConfig: router,
            builder: (context, child) => FTheme(
              data: foruiPalettes['zinc']!.light.touch,
              child: FToaster(child: child!),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      router.push('/explore/wisata');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pumpAndSettle();
      expect(find.text('Pantai Temajuk'), findsOneWidget);

      router.push(ExploreRouter.placeContribute.path);
      await tester.pumpAndSettle();
      expect(find.byType(PlaceContributePage), findsOneWidget);

      router.pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final async = container.read(
        placesBrowseProvider(
          const PlacesBrowseQuery(category: PlaceCategory.wisata),
        ),
      );
      expect(
        find.text('Pantai Temajuk'),
        findsOneWidget,
        reason: 'setelah back async=$async listCalls=${api.listCalls}',
      );
      expect(find.byType(GridView), findsNothing);
    },
  );
}
