import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_repository.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/pages/create_jinye_page.dart';
import 'package:sambasku_mobile/features/jinye/presentation/providers/jinye_create_quota_provider.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_create_quota_gate.dart';
import '../../helpers/l10n_delegates.dart';

class _Auth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, userId: 'u', username: 'saya');
}

class _QuotaRepo extends JinyeRepository {
  _QuotaRepo(this.status, {this.delay = Duration.zero}) : super(Dio());

  final JinyeCreateQuotaStatus status;
  final Duration delay;

  @override
  Future<JinyeCreateQuotaStatus> getCreateQuotaStatus() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return status;
  }
}

class _FixedQuota extends JinyeCreateQuotaController {
  _FixedQuota(this.fixed);

  final JinyeCreateQuotaUiState fixed;

  @override
  JinyeCreateQuotaUiState build() => fixed;
}

JinyeCreateQuotaStatus _coolingStatus({
  Duration remaining = const Duration(minutes: 4, seconds: 12),
  int cooldownSeconds = 300,
}) {
  return JinyeCreateQuotaStatus(
    cooldownSeconds: cooldownSeconds,
    availableAt: DateTime.now().toUtc().add(remaining).toIso8601String(),
  );
}

Widget _app({
  required Widget home,
  required JinyeRepository repo,
  JinyeCreateQuotaUiState? quota,
}) {
  return ProviderScope(
    overrides: [
      authStatusProvider.overrideWith(_Auth.new),
      jinyeRepositoryProvider.overrideWith((ref) => repo),
      if (quota != null)
        jinyeCreateQuotaProvider.overrideWith(() => _FixedQuota(quota)),
    ],
    child: MaterialApp(
      locale: appTestLocale,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: appTestSupportedLocales,
      builder: (context, child) => FTheme(
        data: foruiPalettes[defaultPalette]!.light.touch,
        child: child!,
      ),
      home: home,
    ),
  );
}

void main() {
  testWidgets('loading kuota tampilkan back dan tutup', (tester) async {
    await tester.pumpWidget(
      _app(
        home: const CreateJinyePage(),
        repo: _QuotaRepo(
          _coolingStatus(),
          delay: const Duration(milliseconds: 300),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(FCircularProgress), findsOneWidget);
    expect(find.bySemanticsLabel('Kembali'), findsWidgets);
    expect(find.bySemanticsLabel('Tutup'), findsOneWidget);
    expect(find.text('Tunggu sebentar'), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('gate jeda: copy, back, tutup, tombol Kembali', (tester) async {
    await tester.pumpWidget(
      _app(home: const CreateJinyePage(), repo: _QuotaRepo(_coolingStatus())),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Tunggu sebentar'), findsOneWidget);
    expect(
      find.text(
        'Kamu baru kirim Jinye. Bisa kirim lagi setelah timer habis. Ketuk Kembali kalau mau keluar dulu.',
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Tutup'), findsOneWidget);
    expect(find.widgetWithText(FButton, 'Kembali'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('tombol Kembali pop ke halaman sebelumnya', (tester) async {
    final router = GoRouter(
      initialLocation: '/prev',
      routes: [
        GoRoute(
          path: '/prev',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/jinye/create'),
              child: const Text('buka'),
            ),
          ),
        ),
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('awal')),
        ),
        GoRoute(
          path: '/jinye/create',
          builder: (_, _) => const CreateJinyePage(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          jinyeRepositoryProvider.overrideWith(
            (ref) => _QuotaRepo(_coolingStatus()),
          ),
        ],
        child: MaterialApp.router(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          routerConfig: router,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    expect(find.text('Tunggu sebentar'), findsOneWidget);

    await tester.tap(find.widgetWithText(FButton, 'Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('buka'), findsOneWidget);
    expect(find.text('Tunggu sebentar'), findsNothing);
  });

  testWidgets('tutup tanpa stack ke beranda', (tester) async {
    final router = GoRouter(
      initialLocation: '/jinye/create',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('awal')),
        ),
        GoRoute(
          path: '/jinye/create',
          builder: (_, _) => const CreateJinyePage(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          jinyeRepositoryProvider.overrideWith(
            (ref) => _QuotaRepo(_coolingStatus()),
          ),
        ],
        child: MaterialApp.router(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          routerConfig: router,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('awal'), findsOneWidget);
  });

  testWidgets('gate siap tampilkan copy ready', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _app(
        home: Scaffold(
          body: JinyeCreateQuotaGate(
            textColor: const Color(0xFF111111),
            mutedColor: const Color(0xFF666666),
            onBack: () => tapped = true,
          ),
        ),
        repo: _QuotaRepo(const JinyeCreateQuotaStatus(cooldownSeconds: 300)),
        quota: const JinyeCreateQuotaUiState(
          loading: false,
          remaining: Duration.zero,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Sudah bisa buat Jinye lagi'), findsOneWidget);
    await tester.tap(find.widgetWithText(FButton, 'Kembali'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(tapped, isTrue);
  });

  testWidgets('gate remaining negatif, cooldown 0, sisa kecil', (tester) async {
    await tester.pumpWidget(
      _app(
        home: Scaffold(
          body: JinyeCreateQuotaGate(
            textColor: const Color(0xFF111111),
            mutedColor: const Color(0xFF666666),
            onBack: () {},
          ),
        ),
        repo: _QuotaRepo(const JinyeCreateQuotaStatus(cooldownSeconds: 300)),
        quota: const JinyeCreateQuotaUiState(
          loading: false,
          cooldownSeconds: 0,
          remaining: Duration(milliseconds: -5),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('Sudah bisa buat Jinye lagi'), findsOneWidget);
  });

  testWidgets('gate sisa hampir habis tetap tampil jeda', (tester) async {
    await tester.pumpWidget(
      _app(
        home: Scaffold(
          body: JinyeCreateQuotaGate(
            textColor: const Color(0xFF111111),
            mutedColor: const Color(0xFF666666),
            onBack: () {},
          ),
        ),
        repo: _QuotaRepo(const JinyeCreateQuotaStatus(cooldownSeconds: 300)),
        quota: const JinyeCreateQuotaUiState(
          loading: true,
          cooldownSeconds: 300,
          remaining: Duration(milliseconds: 1),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Tunggu sebentar'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
  });

  testWidgets('gate sisa lebih dari jendela kuota', (tester) async {
    await tester.pumpWidget(
      _app(
        home: Scaffold(
          body: JinyeCreateQuotaGate(
            textColor: const Color(0xFF111111),
            mutedColor: const Color(0xFF666666),
            onBack: () {},
          ),
        ),
        repo: _QuotaRepo(const JinyeCreateQuotaStatus(cooldownSeconds: 300)),
        quota: const JinyeCreateQuotaUiState(
          loading: false,
          cooldownSeconds: 300,
          remaining: Duration(minutes: 10),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('10:00'), findsOneWidget);
  });
}
