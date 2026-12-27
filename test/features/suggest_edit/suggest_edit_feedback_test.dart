import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/suggest_edit/domain/suggest_category.dart';
import 'package:sambasku_mobile/features/suggest_edit/domain/suggest_edit_feedback.dart';
import 'package:sambasku_mobile/features/suggest_edit/presentation/suggest_edit_labels.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';

void main() {
  final l10n = AppLocalizationsId();

  group('suggestEditEntryTileCopy', () {
    test('verifikator: lengkapi kata tanpa antrean', () {
      for (final role in ['admin', 'editor', 'root', 'reviewer']) {
        final copy = suggestEditEntryTileCopy(role, l10n);
        expect(copy.title, 'Perbaiki/lengkapi kata');
        // Nama kapabilitas yang bisa ditambahkan, bukan sekadar "ubah".
        expect(copy.subtitle, contains('makna'));
        expect(copy.subtitle, contains('pelafalan'));
        expect(copy.subtitle, contains('langsung terbit'));
        expect(copy.subtitle, isNot(contains('persetujuan')));
      }
    });

    test('kontributor / null: usulkan + menunggu persetujuan', () {
      for (final role in ['contributor', null]) {
        final copy = suggestEditEntryTileCopy(role, l10n);
        expect(copy.title, 'Usulkan perubahan');
        expect(copy.subtitle, contains('menunggu persetujuan'));
      }
    });
  });

  group('suggestEditPreSubmitCopy', () {
    test('verifikator: CTA simpan', () {
      for (final role in ['admin', 'editor', 'root', 'reviewer']) {
        final copy = suggestEditPreSubmitCopy(role, l10n);
        expect(copy.cta, 'Simpan perubahan');
        expect(copy.ctaBusy, 'Menyimpan...');
      }
    });

    test('kontributor: CTA kirim usulan', () {
      final copy = suggestEditPreSubmitCopy('contributor', l10n);
      expect(copy.cta, 'Kirim usulan');
      expect(copy.ctaBusy, 'Mengirim...');
    });
  });

  group('suggestAfterSubmitNote', () {
    String note(String? role, SuggestCategory c, {required bool verified}) =>
        suggestAfterSubmitNote(
          role: role,
          category: c,
          wordVerified: verified,
          l10n: l10n,
        );

    test('verifikator: langsung tayang', () {
      expect(
        note('admin', SuggestCategory.synonym, verified: true),
        l10n.suggestAfterSubmitApplied,
      );
    });

    test('kontributor: kata terverifikasi selalu ditinjau dulu', () {
      expect(
        note('contributor', SuggestCategory.changeMeaning, verified: true),
        l10n.suggestAfterSubmitQueued,
      );
    });

    test('kontributor: kata belum terverifikasi tergantung kategori', () {
      expect(
        note('contributor', SuggestCategory.changeMeaning, verified: false),
        l10n.suggestAfterSubmitPublishedFirst,
      );
      expect(
        note('contributor', SuggestCategory.addMeaning, verified: false),
        l10n.suggestAfterSubmitQueued,
      );
    });
  });

  group('suggestEditWasSelfApplied', () {
    test('status approved menang atas role contributor', () {
      expect(
        suggestEditWasSelfApplied(
          responseStatus: 'approved',
          actorRole: 'contributor',
        ),
        isTrue,
      );
    });

    test('status pending menang atas role admin', () {
      expect(
        suggestEditWasSelfApplied(
          responseStatus: 'pending',
          actorRole: 'admin',
        ),
        isFalse,
      );
    });

    test('tanpa status: fallback role verifikator', () {
      expect(
        suggestEditWasSelfApplied(responseStatus: null, actorRole: 'reviewer'),
        isTrue,
      );
      expect(
        suggestEditWasSelfApplied(
          responseStatus: null,
          actorRole: 'contributor',
        ),
        isFalse,
      );
    });
  });

  group('suggestEditSuccessToast', () {
    test('self-applied', () {
      expect(
        suggestEditSuccessToast(
          selfApplied: true,
          publishedFirst: false,
          lemma: 'kete',
          l10n: l10n,
        ),
        'Perubahan langsung diterapkan pada "kete".',
      );
    });

    test('pending: isi tayang belum berubah', () {
      expect(
        suggestEditSuccessToast(
          selfApplied: false,
          publishedFirst: false,
          lemma: 'kete',
          l10n: l10n,
        ),
        contains('masuk antrean'),
      );
    });

    test('pending tapi sudah tayang dulu', () {
      expect(
        suggestEditSuccessToast(
          selfApplied: false,
          publishedFirst: true,
          lemma: 'kete',
          l10n: l10n,
        ),
        contains('menunggu persetujuan'),
      );
    });
  });

  group('suggestEditStatusFromResponse', () {
    test('ambil status dari envelope', () {
      expect(
        suggestEditStatusFromResponse({
          'success': true,
          'data': {'status': 'approved', 'suggestion_id': '01H'},
        }),
        'approved',
      );
    });

    test('body rusak → null', () {
      expect(suggestEditStatusFromResponse(null), isNull);
      expect(suggestEditStatusFromResponse({'data': 'x'}), isNull);
    });
  });
}
