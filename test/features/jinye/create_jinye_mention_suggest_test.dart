import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_repository.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/pages/create_jinye_page.dart';
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/features/user_profile/domain/failures/user_profile_failure.dart';
import 'package:sambasku_mobile/features/user_profile/domain/providers/user_profile_domain_providers.dart';
import 'package:sambasku_mobile/features/user_profile/domain/usecases/suggest_mentions_use_case.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _Repo extends JinyeRepository {
  _Repo() : super(Dio());
  @override
  Future<JinyeCreateQuotaStatus> getCreateQuotaStatus() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return const JinyeCreateQuotaStatus(cooldownSeconds: 300);
  }
}

class _FakeSuggest implements SuggestMentionsUseCase {
  final queries = <String>[];

  @override
  Future<Either<UserProfileFailure, List<MentionSuggestion>>> call(
    String q,
  ) async {
    queries.add(q);
    return Either.right(const [
      MentionSuggestion(id: '1', username: 'budi', displayName: 'B'),
    ]);
  }
}

/// Overlay mention baru mount setelah cek kuota selesai. Provider saran
/// autoDispose, jadi listener teks tidak boleh memakai notifier dari build awal.
void main() {
  testWidgets('saran mention muncul setelah cek kuota selesai', (tester) async {
    final suggest = _FakeSuggest();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          jinyeRepositoryProvider.overrideWith((ref) => _Repo()),
          suggestMentionsUseCaseProvider.overrideWith((ref) => suggest),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: const CreateJinyePage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byType(EditableText),
      findsNothing,
      reason: 'kuota masih dicek',
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 100));

    for (final text in ['@', '@b', '@bu', '@bud']) {
      await tester.enterText(find.byType(EditableText), text);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(suggest.queries, ['bud'], reason: 'debounce: satu pencarian saja');
    expect(find.text('@budi'), findsOneWidget);

    await tester.tap(find.text('@budi'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '@budi ',
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('saran mention muncul untuk @ di tengah teks', (tester) async {
    final suggest = _FakeSuggest();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(_Auth.new),
          jinyeRepositoryProvider.overrideWith((ref) => _Repo()),
          suggestMentionsUseCaseProvider.overrideWith((ref) => suggest),
        ],
        child: MaterialApp(
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: const CreateJinyePage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 100));

    // Teks ditulis, lalu kursor dipindah ke tengah: setelah "@bu" di "halo @bu dunia".
    await tester.enterText(find.byType(EditableText), 'halo @bu dunia');
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    editable.controller.selection = const TextSelection.collapsed(offset: 8);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(suggest.queries, ['bu'], reason: 'kursor di tengah harus memicu');
    expect(find.text('@budi'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

class _Auth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, userId: 'u', username: 'saya');
}
