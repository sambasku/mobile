import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sambasku_mobile/features/about/data/datasources/about_api_datasource.dart';
import 'package:sambasku_mobile/features/about/presentation/pages/about_page.dart';
import 'package:sambasku_mobile/features/about/presentation/providers/about_api_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

const _sponsor = AboutSponsorship(
  id: 'mitra-a',
  name: 'Mitra A',
  since: '2024',
  note: '',
  description: 'Mitra kerja sama',
);

const _contributor = AboutContributorName(
  username: 'budi',
  displayName: 'Budi',
);

final _bones = find.byWidgetPredicate((w) => w is Bone);

/// Regresi: halaman Sponsor dan Tim Kami wajib tampil skeleton saat loading.
/// Halaman terpisah lewat [SponsorshipTeamPage.showTeam] (bukan FTabs).
void main() {
  Widget harness(_AboutMode mode, {required bool showTeam}) {
    return ProviderScope(
      overrides: [
        aboutSponsorshipsProvider.overrideWith((ref) {
          return switch (mode) {
            _AboutMode.hang => Completer<List<AboutSponsorship>?>().future,
            _AboutMode.ready => Future.value(const [_sponsor]),
            _AboutMode.failed => Future.value(null),
          };
        }),
        aboutTeamProvider.overrideWith((ref) {
          return switch (mode) {
            _AboutMode.hang => Completer<List<AboutTeamMember>?>().future,
            _AboutMode.ready => Future.value(const <AboutTeamMember>[]),
            _AboutMode.failed => Future.value(null),
          };
        }),
        aboutVerifiersProvider.overrideWith(switch (mode) {
          _AboutMode.hang => _HangVerifiers.new,
          _AboutMode.ready => _ReadyVerifiers.new,
          _AboutMode.failed => _FailedVerifiers.new,
        }),
        aboutContributorsProvider.overrideWith(switch (mode) {
          _AboutMode.hang => _HangContributors.new,
          _AboutMode.ready => _ReadyContributors.new,
          _AboutMode.failed => _FailedContributors.new,
        }),
      ],
      child: MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: FToaster(
            child: SponsorshipTeamPage(showTeam: showTeam),
          ),
        ),
      ),
    );
  }

  testWidgets('tab sponsor: skeleton saat loading, bukan kosong', (
    tester,
  ) async {
    await tester.pumpWidget(harness(_AboutMode.hang, showTeam: false));
    await tester.pump();

    expect(_bones, findsWidgets);
  });

  testWidgets('tab tim: skeleton saat loading, bukan kosong', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(harness(_AboutMode.hang, showTeam: true));
    await tester.pump();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await tester.pump();

    expect(_bones, findsWidgets);
  });

  testWidgets('data selesai: konten tampil tanpa skeleton', (tester) async {
    await tester.pumpWidget(harness(_AboutMode.ready, showTeam: false));
    await tester.pumpAndSettle();

    expect(_bones, findsNothing);
    expect(find.text('Mitra A'), findsOneWidget);

    await tester.pumpWidget(harness(_AboutMode.ready, showTeam: true));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Warga'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Budi'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(_bones, findsNothing);
    expect(find.text('Budi'), findsOneWidget);
  });

  testWidgets('gagal fetch: section hilang, halaman tetap utuh', (
    tester,
  ) async {
    await tester.pumpWidget(harness(_AboutMode.failed, showTeam: false));
    await tester.pumpAndSettle();

    expect(_bones, findsNothing);
    expect(find.text('Mitra A'), findsNothing);
    expect(find.text('Belum ada sponsor untuk saat ini'), findsOneWidget);
    expect(find.text('Lihat penawaran sponsorship'), findsOneWidget);
  });
}

enum _AboutMode { hang, ready, failed }

class _HangContributors extends AboutContributors {
  @override
  Future<AboutContributorsState?> build() =>
      Completer<AboutContributorsState?>().future;
}

class _ReadyContributors extends AboutContributors {
  @override
  Future<AboutContributorsState?> build() async =>
      const AboutContributorsState(items: [_contributor]);
}

class _FailedContributors extends AboutContributors {
  @override
  Future<AboutContributorsState?> build() async => null;
}

class _HangVerifiers extends AboutVerifiers {
  @override
  Future<AboutVerifiersState?> build() =>
      Completer<AboutVerifiersState?>().future;
}

class _ReadyVerifiers extends AboutVerifiers {
  @override
  Future<AboutVerifiersState?> build() async => const AboutVerifiersState(
        items: [],
      );
}

class _FailedVerifiers extends AboutVerifiers {
  @override
  Future<AboutVerifiersState?> build() async => null;
}
