import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/discussion/domain/discussion_models.dart';
import 'package:sambasku_mobile/features/discussion/presentation/pages/discussion_detail_page.dart';
import 'package:sambasku_mobile/features/discussion/presentation/providers/discussion_list_providers.dart';

import '../../helpers/l10n_delegates.dart';

class _GuestAuth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(isAuth: false);
}

class _StubDetail extends DiscussionDetailController {
  _StubDetail(super.discussionId, this._item);

  final DiscussionItem _item;

  @override
  Future<DiscussionDetailState> build() async =>
      DiscussionDetailState(item: _item);
}

DiscussionItem _item({String status = 'published'}) => DiscussionItem(
  id: 'd1',
  userId: 'u1',
  username: 'budiaja',
  body: 'Apa arti kata ini?',
  images: const [],
  status: status,
  pinnedReplyId: null,
  createdAt: '2026-12-01T10:00:00.000Z',
  replies: const [
    DiscussionReply(
      id: 'r1',
      userId: 'u2',
      username: 'sariaja',
      body: 'Artinya makan bersama',
      status: 'published',
      isVerifier: false,
      isPinned: false,
      createdAt: '2026-12-01T11:00:00.000Z',
    ),
  ],
);

void main() {
  Future<void> pump(WidgetTester tester, DiscussionItem item) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(_GuestAuth.new),
          discussionDetailProvider('d1')
              .overrideWith(() => _StubDetail('d1', item)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          locale: appTestLocale,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: const DiscussionDetailPage(id: 'd1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('bar "Balasan (n)" membuka sheet berisi balasan', (tester) async {
    await pump(tester, _item());

    // Balasan tidak lagi inline di halaman; hanya bar di bawah.
    expect(find.text('Balasan (1)'), findsOneWidget);
    expect(find.text('Artinya makan bersama'), findsNothing);

    await tester.tap(find.text('Balasan (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Artinya makan bersama'), findsOneWidget);
    // Belum masuk: ajakan login, bukan composer.
    expect(find.text('Masuk untuk membalas'), findsOneWidget);
  });

  testWidgets('belum tayang: tanpa bar, tampil teks terkunci', (tester) async {
    await pump(tester, _item(status: 'pending_review'));

    expect(find.textContaining('Balasan ('), findsNothing);
    expect(
      find.text('Balasan dibuka setelah permintaan ditayangkan.'),
      findsOneWidget,
    );
  });
}
