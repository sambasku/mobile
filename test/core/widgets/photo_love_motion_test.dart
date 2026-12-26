import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/image_preview.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/shared/entity_comments/entity_comment.dart';
import 'package:sambasku_mobile/shared/entity_comments/entity_comment_providers.dart';
import 'package:sambasku_mobile/shared/entity_comments/photo_love_api.dart';
import 'package:sambasku_mobile/shared/entity_comments/photo_love_providers.dart';
import 'package:sambasku_mobile/shared/widgets/interaction_motion.dart';

import '../../helpers/l10n_delegates.dart';

class _Auth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(isAuth: true);
}

class _Comments extends EntityCommentListController {
  _Comments(super.key);

  @override
  Future<EntityCommentListState> build() async =>
      const EntityCommentListState(items: []);
}

class _Photos extends PhotoLoveCache {
  final request = Completer<PhotoLoveState>();

  @override
  Map<String, PhotoLoveState> build() => const {
    'place/a': PhotoLoveState(count: 2, lovedByMe: false),
    'place/b': PhotoLoveState(count: 9, lovedByMe: true),
  };

  @override
  Future<void> prefetch(List<String?> photoKeys) async {}

  @override
  Future<PhotoLoveState> toggle(
    String photoKey, {
    required bool currentlyLoved,
  }) => request.future;
}

void main() {
  testWidgets(
    'love langsung terlihat, kegagalan setelah geser hanya membatalkan foto asal',
    (tester) async {
      final photos = _Photos();
      final container = ProviderContainer(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          photoLoveCacheProvider.overrideWith(() => photos),
          for (final key in const [
            EntityCommentListKey(EntityCommentTarget.photo, 'place/a'),
            EntityCommentListKey(EntityCommentTarget.photo, 'place/b'),
          ])
            entityCommentListControllerProvider(key)
                .overrideWith(() => _Comments(key)),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authStatusProvider.future);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: MaterialApp(
              localizationsDelegates: appLocalizationDelegates,
              supportedLocales: appTestSupportedLocales,
              locale: appTestLocale,
              home: const ImagePreview(
                urls: [
                  'assets/images/place/hero.webp',
                  'assets/images/place/hero.webp',
                ],
                photoKeys: ['place/a', 'place/b'],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(FLucideIcons.heart));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(find.text('3'), findsOneWidget);
      final heart = find.descendant(
        of: find.byType(SelectionPop),
        matching: find.byType(ScaleTransition),
      );
      expect(tester.widget<ScaleTransition>(heart).scale.value, greaterThan(1));
      final pages = tester.widget<PageView>(find.byType(PageView));
      pages.controller!.jumpToPage(1);
      await tester.pumpAndSettle();
      expect(find.text('9'), findsOneWidget);
      photos.request.completeError(StateError('gagal menyimpan'));
      await tester.pumpAndSettle();
      final cache = container.read(photoLoveCacheProvider);
      expect(cache['place/a']!.count, 2);
      expect(cache['place/b']!.count, 9);
      expect(find.text('9'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
