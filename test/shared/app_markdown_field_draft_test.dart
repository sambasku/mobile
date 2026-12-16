import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/state/form_draft_attachments.dart';
import 'package:sambasku_mobile/shared/state/local_form_draft_store.dart';
import 'package:sambasku_mobile/shared/widgets/markdown/app_markdown_field.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HostDraft {
  const _HostDraft({required this.desc});
  final String desc;
  bool get hasContent => desc.trim().isNotEmpty;
}

class _DraftFormHost extends ConsumerStatefulWidget {
  const _DraftFormHost({super.key, this.draftKeyId = 'test:markdown:new'});

  final String draftKeyId;

  @override
  ConsumerState<_DraftFormHost> createState() => _DraftFormHostState();
}

class _DraftFormHostState extends ConsumerState<_DraftFormHost>
    with LocalDraftKeeper<_HostDraft> {
  final _desc = TextEditingController();

  String get currentDesc => _desc.text;

  @override
  String get draftKey => widget.draftKeyId;

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => _desc.text;

  @override
  _HostDraft captureDraft() => _HostDraft(desc: _desc.text);

  @override
  void restoreDraft(_HostDraft draft) {
    _desc.text = draft.desc;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_HostDraft draft) => {'desc': draft.desc};

  @override
  _HostDraft? decodeDraft(Map<String, dynamic> map) =>
      _HostDraft(desc: map['desc']?.toString() ?? '');

  Future<void> resetForm() async {
    _desc.clear();
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  Future<void> submitForm() async {
    await commitLocalDraft();
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([_desc]);
    unawaited(loadLocalDraft());
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      child: AppMarkdownField(
        label: 'Deskripsi',
        value: _desc.text,
        placeholder: 'Tulis deskripsi',
        onChanged: (next) {
          _desc.text = next;
          setState(() {});
          noteDraftChanged();
        },
      ),
    );
  }
}

FThemeData _testTheme() {
  final colors = FColors(
    brightness: Brightness.light,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    barrier: const Color(0x33000000),
    background: const Color(0xFFFFFFFF),
    foreground: const Color(0xFF0A0A0A),
    primary: const Color(0xFF171717),
    primaryForeground: const Color(0xFFFAFAFA),
    secondary: const Color(0xFFF5F5F5),
    secondaryForeground: const Color(0xFF171717),
    muted: const Color(0xFFF5F5F5),
    mutedForeground: const Color(0xFF737373),
    destructive: const Color(0xFFE7000B),
    destructiveForeground: const Color(0xFFFAFAFA),
    error: const Color(0xFFE7000B),
    errorForeground: const Color(0xFFFAFAFA),
    card: const Color(0xFFFFFFFF),
    border: const Color(0xFFE5E5E5),
  );
  return FThemeData(
    colors: colors,
    touch: true,
    typography: FTypography.inherit(colors: colors, touch: true),
  );
}

Widget _app(Widget home) {
  final theme = _testTheme();
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('id'),
      theme: theme.toApproximateMaterialTheme(),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, content) => FTheme(data: theme, child: content!),
      home: home,
    ),
  );
}

void main() {
  late Directory tempRoot;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempRoot = await Directory.systemTemp.createTemp('app_md_draft_test_');
    formDraftDocumentsRootOverride = tempRoot;
    await LocalFormDraftStore.instance.clearAll();
  });

  tearDown(() async {
    await LocalFormDraftStore.instance.clearAll();
    formDraftDocumentsRootOverride = null;
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  testWidgets('live-saves draft while typing in MarkdownEditorPage before Selesai', (
    tester,
  ) async {
    const key = 'test:markdown:live';
    await tester.pumpWidget(_app(const _DraftFormHost(draftKeyId: key)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tulis deskripsi'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Pantai **Temajuk** di ujung Sambas.',
    );
    // Tunggu debounce 400ms tanpa menekan Selesai (simulasi app kill saat ngetik).
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });

    LocalFormDraftStore.instance.clearMemoryOnly();
    final saved = await tester.runAsync(
      () => LocalFormDraftStore.instance.load(key),
    );
    expect(saved?['desc'], 'Pantai **Temajuk** di ujung Sambas.');
  });

  testWidgets('restores markdown draft into AppMarkdownField and editor', (
    tester,
  ) async {
    const key = 'test:markdown:restore';
    await tester.runAsync(
      () => LocalFormDraftStore.instance.save(key, {
        'desc': '## Sejarah\n\n**Sambas** kaya budaya.',
      }),
    );
    LocalFormDraftStore.instance.clearMemoryOnly();

    final hostKey = GlobalKey<_DraftFormHostState>();
    await tester.pumpWidget(
      _app(_DraftFormHost(key: hostKey, draftKeyId: key)),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    expect(hostKey.currentState!.currentDesc, '## Sejarah\n\n**Sambas** kaya budaya.');
    expect(find.textContaining('Sejarah Sambas kaya budaya.'), findsOneWidget);

    // Buka editor: teks Markdown mentah tetap utuh.
    await tester.tap(find.textContaining('Sejarah Sambas kaya budaya.'));
    await tester.pumpAndSettle();
    final tf = tester.widget<TextField>(find.byType(TextField));
    expect(tf.controller!.text, '## Sejarah\n\n**Sambas** kaya budaya.');
  });

  testWidgets('keluar dari MarkdownEditorPage lewat Back menyimpan draf', (
    tester,
  ) async {
    const key = 'test:markdown:exit-save';
    final hostKey = GlobalKey<_DraftFormHostState>();
    await tester.pumpWidget(
      _app(_DraftFormHost(key: hostKey, draftKeyId: key)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tulis deskripsi'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Ketikan sementara');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));

    // Tap tombol kembali -> pilih Keluar dan simpan draf.
    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar dan simpan draf'));
    await tester.pumpAndSettle();

    expect(hostKey.currentState!.currentDesc, 'Ketikan sementara');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));

    LocalFormDraftStore.instance.clearMemoryOnly();
    final saved = await tester.runAsync(
      () => LocalFormDraftStore.instance.load(key),
    );
    expect(saved?['desc'], 'Ketikan sementara');
  });

  testWidgets('large markdown draft offloads, hydrates, and clears on reset', (
    tester,
  ) async {
    const key = 'test:markdown:large';
    final bigMd = '# Panjang\n\n${'kata ' * 1000}';
    expect(bigMd.length, greaterThan(formDraftLargeTextThreshold));

    final hostKey = GlobalKey<_DraftFormHostState>();
    await tester.pumpWidget(
      _app(_DraftFormHost(key: hostKey, draftKeyId: key)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tulis deskripsi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), bigMd);
    await tester.pump();
    await tester.tap(find.text('Selesai'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() => hostKey.currentState!.flushLocalDraftAsync());
    await tester.pump();

    // Pastikan payload di prefs benar-benar ter-offload ke file.
    LocalFormDraftStore.instance.clearMemoryOnly();
    final rawOffloaded = await tester.runAsync(
      () => LocalFormDraftStore.instance.load(key),
    );
    expect(rawOffloaded?['desc'], isA<Map>());
    expect((rawOffloaded?['desc'] as Map)['_draftFile'], 'field_desc.txt');

    // Simulasi app kill lalu buka ulang form.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    LocalFormDraftStore.instance.clearMemoryOnly();

    final restoredKey = GlobalKey<_DraftFormHostState>();
    await tester.pumpWidget(
      _app(_DraftFormHost(key: restoredKey, draftKeyId: key)),
    );
    await tester.runAsync(() => restoredKey.currentState!.loadLocalDraft());
    await tester.pump();

    expect(restoredKey.currentState!.currentDesc, bigMd);

    // Reset membersihkan UI dan disk.
    await tester.runAsync(() => restoredKey.currentState!.resetForm());
    await tester.pumpAndSettle();
    expect(restoredKey.currentState!.currentDesc, isEmpty);
    expect(find.text('Tulis deskripsi'), findsOneWidget);

    LocalFormDraftStore.instance.clearMemoryOnly();
    final afterReset = await tester.runAsync(
      () => LocalFormDraftStore.instance.load(key),
    );
    expect(afterReset, isNull);
  });
}
