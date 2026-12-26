import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_repository.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/pages/create_jinye_page.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_ask_card.dart';

import '../../helpers/l10n_delegates.dart';

class _Auth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, userId: 'u', username: 'saya');
}

class _ReadyQuotaRepo extends JinyeRepository {
  _ReadyQuotaRepo() : super(Dio());

  @override
  Future<JinyeCreateQuotaStatus> getCreateQuotaStatus() async {
    return const JinyeCreateQuotaStatus(cooldownSeconds: 300);
  }
}

Future<void> _pumpCreatePage(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authStatusProvider.overrideWith(_Auth.new),
        jinyeRepositoryProvider.overrideWith((ref) => _ReadyQuotaRepo()),
      ],
      child: MaterialApp(
        locale: appTestLocale,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: appTestSupportedLocales,
        builder: (context, child) => FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: child!,
        ),
        home: const CreateJinyePage(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _enterAskMode(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Tanya arti'));
  await tester.pump();
  await tester.pump();
  expect(find.byType(JinyeAskComposeOverlay), findsOneWidget);
  expect(find.text('Tulis kosakata sambas'), findsWidgets);
}

void main() {
  testWidgets('dari Tanya arti, tap foto langsung keluar mode tanya', (
    tester,
  ) async {
    await _pumpCreatePage(tester);
    await _enterAskMode(tester);

    await tester.tap(find.bySemanticsLabel('Tambah foto'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(JinyeAskComposeOverlay), findsNothing);
    expect(find.text('Tulis kosakata sambas'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).maxLength, 500);

    await tester.tapAt(const Offset(8, 8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(EditableText), 'halo jinye');
    await tester.pump();
    expect(find.byType(JinyeAskComposeOverlay), findsNothing);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'halo jinye',
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('dari Tanya arti, tap suara langsung keluar mode tanya', (
    tester,
  ) async {
    await _pumpCreatePage(tester);
    await _enterAskMode(tester);

    await tester.tap(find.bySemanticsLabel('Rekam suara'));
    await tester.pump();
    await tester.pump();

    // Sheet rekam nunggu izin mic; di tes izin bisa gagal. Mode tanya tetap harus mati.
    expect(find.byType(JinyeAskComposeOverlay), findsNothing);
    expect(find.text('Tulis kosakata sambas'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).maxLength, 500);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
