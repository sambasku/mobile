import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/entity_comments/entity_comments_section.dart';

import '../../helpers/l10n_delegates.dart';

void _noop() {}

void main() {
  testWidgets('CommentEntryBar pakai inset 2/3 seperti bottom nav Home', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: appTestSupportedLocales,
        locale: appTestLocale,
        builder: (context, child) => FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: child!,
        ),
        home: const Align(
          alignment: Alignment.bottomCenter,
          child: CommentEntryBar(label: 'Komentar (0)', onTap: _noop),
        ),
      ),
    );

    final bar = tester.getRect(find.byType(CommentEntryBar));
    expect(bar.bottom, 844);

    // Tinggi isi 12+36+12, plus inset 2/3 * 34. Bukan SafeArea penuh 34.
    expect(bar.height, closeTo(60 + 34 * 2 / 3, 1.5));
  });
}
