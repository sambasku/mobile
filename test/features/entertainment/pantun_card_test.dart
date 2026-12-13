import 'package:material_ui/material_ui.dart'
    show FontWeight, Locale, MaterialApp, Scaffold, Text, Widget;
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/verified_badge_icon.dart';
import 'package:sambasku_mobile/features/entertainment/domain/pantun_models.dart';
import 'package:sambasku_mobile/features/entertainment/presentation/widgets/pantun_card.dart';
import 'package:sambasku_mobile/features/entertainment/presentation/widgets/pantun_reactions_wrap.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';

Pantun _pantun({
  String? displayName = 'Bujang Sambas',
  String? username = 'bujang_sambas',
  bool isVerifier = false,
  String? parentId,
  String scheme = 'ABAB',
  PantunReactionSummary? reactionSummary,
}) => Pantun(
  id: 'p1',
  userId: 'u1',
  username: username,
  displayName: displayName,
  avatarUrl: null,
  parentId: parentId,
  language: 'id',
  themeId: null,
  rhymeScheme: scheme,
  lines: const [
    'Pagi hari ke pasar sambas',
    'Beli ikan sama terasi',
    'Kalau memang nak berbalas',
    'Balas pantun jangan tangisi',
  ],
  status: 'published',
  createdAt: DateTime(2026, 10, 25),
  updatedAt: null,
  isVerifier: isVerifier,
  reactionSummary: reactionSummary,
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool withProviderScope = false,
  }) {
    final themed = FTheme(
      data: foruiPalettes['zinc']!.light.touch,
      child: MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: Scaffold(body: child),
      ),
    );
    return tester.pumpWidget(
      withProviderScope ? ProviderScope(child: themed) : themed,
    );
  }

  testWidgets('handle @username tampil di baris bawah nama', (tester) async {
    await pump(tester, PantunCard(pantun: _pantun(), showReactions: false));

    expect(find.text('Bujang Sambas'), findsOneWidget);
    expect(find.text('@bujang_sambas'), findsOneWidget);
    // Handle tidak sebaris dengan nama: nama di atas handle.
    final nameY = tester.getTopLeft(find.text('Bujang Sambas')).dy;
    final handleY = tester.getTopLeft(find.text('@bujang_sambas')).dy;
    expect(handleY, greaterThan(nameY));
  });

  testWidgets('tanpa display name: label = username, handle disembunyikan', (
    tester,
  ) async {
    await pump(
      tester,
      PantunCard(pantun: _pantun(displayName: null), showReactions: false),
    );

    expect(find.text('bujang_sambas'), findsOneWidget);
    expect(find.text('@bujang_sambas'), findsNothing);
  });

  testWidgets('penulis verifikator: centang tampil', (tester) async {
    await pump(
      tester,
      PantunCard(pantun: _pantun(isVerifier: true), showReactions: false),
    );

    expect(find.byType(VerifiedBadgeIcon), findsOneWidget);
  });

  testWidgets('showReactions false: wrap reaksi tidak dirender', (tester) async {
    await pump(tester, PantunCard(pantun: _pantun(), showReactions: false));

    expect(find.byType(PantunReactionsWrap), findsNothing);
  });

  testWidgets('dengan reactionSummary: count love dirender', (tester) async {
    await pump(
      tester,
      PantunCard(
        pantun: _pantun(
          reactionSummary: const JinyeReactionSummary(
            countsByKind: {'love': 3, 'haha': 1},
            total: 4,
          ),
        ),
      ),
      withProviderScope: true,
    );

    expect(find.byType(PantunReactionsWrap), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('badge pola rima tidak ditampilkan', (tester) async {
    await pump(
      tester,
      PantunCard(pantun: _pantun(scheme: 'ABAB'), showReactions: false),
    );

    expect(find.text('ABAB'), findsNothing);
  });

  testWidgets('baris pembayang redup, baris isi tegas', (tester) async {
    await pump(tester, PantunCard(pantun: _pantun(), showReactions: false));

    final pembayang = tester.widget<Text>(
      find.text('Pagi hari ke pasar sambas'),
    );
    final isi = tester.widget<Text>(find.text('Kalau memang nak berbalas'));

    expect(pembayang.style?.fontWeight, FontWeight.w400);
    expect(isi.style?.fontWeight, FontWeight.w600);
    expect(pembayang.style?.color, isNot(isi.style?.color));
  });

  testWidgets('footer hapus + reaksi: keduanya tetap dirender', (tester) async {
    await pump(
      tester,
      PantunCard(
        pantun: _pantun(
          reactionSummary: const JinyeReactionSummary(
            countsByKind: {'love': 3},
            total: 3,
          ),
        ),
        footer: PantunActionRow.delete(onDelete: () {}),
      ),
      withProviderScope: true,
    );

    expect(find.byType(PantunReactionsWrap), findsOneWidget);
    expect(find.byIcon(FLucideIcons.trash), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('footer hapus: ikon trash saja, label lewat Semantics', (
    tester,
  ) async {
    await pump(
      tester,
      PantunCard(
        pantun: _pantun(),
        showReactions: false,
        footer: PantunActionRow.delete(onDelete: () {}),
      ),
    );
    expect(find.text('Hapus'), findsNothing);
    expect(find.byIcon(FLucideIcons.trash), findsOneWidget);
    expect(find.byIcon(FLucideIcons.flag), findsNothing);
    expect(
      tester.getSemantics(find.byIcon(FLucideIcons.trash)),
      matchesSemantics(
        label: 'Hapus',
        isButton: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
  });

  testWidgets('footer lapor: ikon flag saja, label lewat Semantics', (
    tester,
  ) async {
    await pump(
      tester,
      PantunCard(
        pantun: _pantun(),
        showReactions: false,
        footer: PantunActionRow.report(onReport: () {}),
      ),
    );
    expect(find.text('Laporkan'), findsNothing);
    expect(find.byIcon(FLucideIcons.flag), findsOneWidget);
    expect(find.byIcon(FLucideIcons.trash), findsNothing);
    expect(
      tester.getSemantics(find.byIcon(FLucideIcons.flag)),
      matchesSemantics(
        label: 'Laporkan',
        isButton: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
  });
}
