import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_lemma_body.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_link_lemma_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  group('jinyeMentionUsernameFromToken', () {
    test('ambil username dari token diawali @', () {
      expect(jinyeMentionUsernameFromToken('@alice'), 'alice');
      expect(jinyeMentionUsernameFromToken('@alice,'), 'alice');
    });

    test('tolak anonim, tanpa @, dan terlalu pendek', () {
      expect(jinyeMentionUsernameFromToken('@anonim'), isNull);
      expect(jinyeMentionUsernameFromToken('alice'), isNull);
      expect(jinyeMentionUsernameFromToken('@a'), isNull);
      expect(jinyeMentionUsernameFromToken('x@alice'), isNull);
    });

    test('jinyeTokenLooksLikeMention: diawali @', () {
      expect(jinyeTokenLooksLikeMention('@alice'), isTrue);
      expect(jinyeTokenLooksLikeMention('@a'), isTrue);
      expect(jinyeTokenLooksLikeMention('alice'), isFalse);
    });
  });

  group('ThreadLemmaBody mention tap', () {
    testWidgets('komentar tanpa quote: tap @alice ke onMentionTap', (
      tester,
    ) async {
      String? mentioned;
      var wordTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: Scaffold(
              body: ThreadLemmaBody(
                body: '@alice apam',
                links: const [],
                onMentionTap: (u) => mentioned = u,
                onWordTap: (_, _) => wordTaps++,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rich = tester.widget<RichText>(find.byType(RichText).first);
      var hit = false;
      void visit(InlineSpan span) {
        if (span is! TextSpan) return;
        if (span.text == '@alice' && span.recognizer is TapGestureRecognizer) {
          (span.recognizer! as TapGestureRecognizer).onTap?.call();
          hit = true;
        }
        final children = span.children;
        if (children != null) {
          for (final child in children) {
            visit(child);
          }
        }
      }

      visit(rich.text);
      expect(hit, isTrue);
      expect(mentioned, 'alice');
      expect(wordTaps, 0);
    });
  });

  group('JinyeLemmaBody mention tap', () {
    Future<void> pumpBody(
      WidgetTester tester, {
      required String body,
      required ValueChanged<String> onMentionTap,
      required void Function(JinyeSpanSelection, dynamic) onWordTap,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: Scaffold(
              body: JinyeLemmaBody(
                body: body,
                links: const [],
                onMentionTap: onMentionTap,
                onWordTap: onWordTap,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void invokeSpanTap(WidgetTester tester, String label) {
      final rich = tester.widget<RichText>(find.byType(RichText).first);
      var hit = false;
      void visit(InlineSpan span) {
        if (span is! TextSpan) return;
        if (span.text == label && span.recognizer is TapGestureRecognizer) {
          (span.recognizer! as TapGestureRecognizer).onTap?.call();
          hit = true;
        }
        final children = span.children;
        if (children != null) {
          for (final child in children) {
            visit(child);
          }
        }
      }

      visit(rich.text);
      expect(hit, isTrue, reason: 'span "$label" harus tappable');
    }

    testWidgets('tap @alice panggil onMentionTap, bukan onWordTap', (
      tester,
    ) async {
      String? mentioned;
      var wordTaps = 0;

      await pumpBody(
        tester,
        body: '@alice apam',
        onMentionTap: (u) => mentioned = u,
        onWordTap: (_, _) => wordTaps++,
      );

      invokeSpanTap(tester, '@alice');

      expect(mentioned, 'alice');
      expect(wordTaps, 0);
    });

    testWidgets('tap kata biasa tetap onWordTap', (tester) async {
      String? mentioned;
      JinyeSpanSelection? wordSpan;

      await pumpBody(
        tester,
        body: '@alice apam',
        onMentionTap: (u) => mentioned = u,
        onWordTap: (span, _) => wordSpan = span,
      );

      invokeSpanTap(tester, 'apam');

      expect(mentioned, isNull);
      expect(wordSpan?.text, 'apam');
    });
  });
}
