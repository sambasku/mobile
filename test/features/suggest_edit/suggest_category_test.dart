import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/suggest_edit/domain/suggest_category.dart';

void main() {
  test('tiap kategori ada di tepat satu kelompok daftar', () {
    final grouped = [
      for (final g in SuggestCategoryGroup.values) ...g.categories,
    ];
    expect(grouped, hasLength(SuggestCategory.values.length));
    expect(grouped.toSet(), SuggestCategory.values.toSet());
  });

  test('kategori tanpa sasaran disembunyikan', () {
    final none = availableSuggestCategories(hasMeaning: false, hasImage: false);
    expect(none, isNot(contains(SuggestCategory.changeMeaning)));
    expect(none, isNot(contains(SuggestCategory.changeWordClass)));
    expect(none, isNot(contains(SuggestCategory.addExample)));
    expect(none, isNot(contains(SuggestCategory.changePhoto)));
    expect(none, isNot(contains(SuggestCategory.changeExample)));
    expect(none, isNot(contains(SuggestCategory.changePronunciation)));
    expect(none, contains(SuggestCategory.addMeaning));
    expect(none, contains(SuggestCategory.changeWordType));
    expect(none, contains(SuggestCategory.changeCategories));
    expect(
      availableSuggestCategories(
        hasMeaning: true,
        hasImage: true,
        hasExample: true,
        hasPronunciation: true,
      ),
      SuggestCategory.values,
    );
    expect(
      availableSuggestCategories(hasMeaning: true, hasImage: true),
      isNot(contains(SuggestCategory.changeExample)),
    );
    expect(
      availableSuggestCategories(hasMeaning: true, hasImage: true),
      isNot(contains(SuggestCategory.changePronunciation)),
    );
  });

  test('ubah pelafalan: tanpa perubahan = null', () {
    expect(
      buildChangePronunciation(
        pronunciationId: 'p1',
        originalValue: 'sa.dap',
        value: 'sa.dap',
      ),
      isNull,
    );
    expect(
      buildChangePronunciation(
        pronunciationId: 'p1',
        originalValue: 'sa.dap',
        value: 'sa.dap ',
      ),
      isNull,
    );
    expect(
      buildChangePronunciation(
        pronunciationId: 'p1',
        originalValue: 'sa.dap',
        value: 'sa.dapʰ',
      ),
      {
        'pronunciations': [
          {
            'pronunciation_id': 'p1',
            'action': 'update',
            'value': 'sa.dapʰ',
          },
        ],
      },
    );
    expect(SuggestCategory.changePronunciation.code, 'change_pronunciation');
  });

  test('#244 ubah contoh: tanpa perubahan = null', () {
    expect(
      buildChangeExample(
        exampleId: 'e1',
        originalSourceSentence: 'A makatn.',
        sourceSentence: 'A makatn.',
        originalTargetSentence: 'A makan.',
        targetSentence: 'A makan.',
      ),
      isNull,
    );
    final out = buildChangeExample(
      exampleId: 'e1',
      originalSourceSentence: 'A makatn.',
      sourceSentence: 'A makan.',
      originalTargetSentence: 'A makan.',
      targetSentence: 'Dia makan.',
    )!;
    expect(out['examples'], [
      {
        'example_id': 'e1',
        'action': 'update',
        'source_sentence': 'A makan.',
        'target_sentence': 'Dia makan.',
      },
    ]);
  });

  test('ubah jenis entri: sama = null, berbeda kirim word_type', () {
    expect(
      buildChangeWordType(originalWordType: 'word', wordType: 'word'),
      isNull,
    );
    expect(buildChangeWordType(originalWordType: 'word', wordType: 'idiom'), {
      'word_type': 'idiom',
    });
    expect(SuggestCategory.changeWordType.code, 'change_word_type');
  });

  test(
    'ubah makna: tanpa perubahan = null, padanan saja tidak bawa definisi',
    () {
      Map<String, dynamic>? build(String def, String pad) =>
          buildChangeMeaning(
            meanings: [
              (
                meaningId: 'm1',
                originalDefinition: 'lama',
                definition: def,
                originalPadanan: 'makan',
                padanan: pad,
              ),
            ],
            padananLanguageId: 'idn',
          );
      expect(build(' lama ', 'makan'), isNull);
      expect(build('lama', ''), isNull);
      final m = (build('lama', 'santap')!['meanings'] as List).single as Map;
      expect(m.containsKey('definition'), isFalse);
      expect(m.containsKey('word_class_id'), isFalse);
      expect((m['translations'] as List).single['translation_text'], 'santap');
    },
  );

  test('#230 ubah makna multi: hanya makna yang berubah terkirim', () {
    Map<String, dynamic>? build() => buildChangeMeaning(
      meanings: [
        (
          meaningId: 'm1',
          originalDefinition: 'lama',
          definition: 'baru',
          originalPadanan: 'makan',
          padanan: 'makan',
        ),
        (
          meaningId: 'm2',
          originalDefinition: 'diam',
          definition: 'diam',
          originalPadanan: 'tidak bergerak',
          padanan: 'tidak bergerak',
        ),
        (
          meaningId: 'm3',
          originalDefinition: 'sama',
          definition: 'sama',
          originalPadanan: 'rusak',
          padanan: 'pecah',
        ),
      ],
      padananLanguageId: 'idn',
    );
    final rows = build()!['meanings'] as List;
    expect(rows, hasLength(2));
    expect((rows[0] as Map)['meaning_id'], 'm1');
    expect((rows[0] as Map).containsKey('translations'), isFalse);
    expect((rows[1] as Map)['meaning_id'], 'm3');
    expect(
      ((rows[1] as Map)['translations'] as List).single['translation_text'],
      'pecah',
    );
  });

  test('ubah kelas kata: sama = null', () {
    expect(
      buildChangeWordClass(
        meaningId: 'm1',
        originalWordClassId: 'n',
        wordClassId: 'n',
      ),
      isNull,
    );
  });

  test('variasi: lemma dan duplikat dibuang, hapus membawa tipe asli', () {
    final out =
        buildVariants(
              lemma: 'kete',
              existingForms: ['kate'],
              addForms: ['Kete', 'kate', 'katee', 'katee'],
              removeFormTypes: {'kate': 'alternative'},
            )!['variants']
            as List;
    expect(out, [
      {'action': 'add', 'form': 'katee', 'variant_type': 'alternative'},
      {'action': 'remove', 'form': 'kate', 'variant_type': 'alternative'},
    ]);
  });

  test('field API dipetakan ke field form', () {
    expect(suggestFieldKey('meanings.0.definition'), 'definition');
    expect(
      suggestFieldKey('meanings.0.translations.0.translation_text'),
      'padanan',
    );
    expect(suggestFieldKey('word_type'), 'word_type');
    expect(suggestFieldKey('proposed_changes'), isNull);
  });

  test('relasi baru: tipe ikut kategori, tanpa perubahan = null', () {
    expect(
      buildRelations(
        relationType: 'variant_of',
        addLemmas: [],
        removeWordIds: [],
      ),
      isNull,
    );
    final out =
        buildRelations(
              relationType: 'derived_from',
              addLemmas: ['akar'],
              removeWordIds: ['w3'],
            )!['relations']
            as List;
    expect(out, [
      {'action': 'add', 'relation_type': 'derived_from', 'lemma': 'akar'},
      {'action': 'remove', 'relation_type': 'derived_from', 'word_id': 'w3'},
    ]);
  });

  test('kelompok: usul grup baru dan keluar dari grup', () {
    expect(buildGroups(), isNull);
    final out =
        buildGroups(
              newGroupName: 'kenapa',
              newGroupDescription: '  alasan  ',
              newGroupLemmas: ['ngape'],
              leaveGroupIds: ['g1'],
            )!['groups']
            as List;
    expect(out, [
      {
        'action': 'add',
        'name': 'kenapa',
        'description': 'alasan',
        'lemmas': ['ngape'],
      },
      {'action': 'remove', 'group_id': 'g1'},
    ]);
  });

  test('kelompok: gabung grup yang sudah ada tanpa nama baru', () {
    final out = buildGroups(joinGroupId: 'g1')!['groups'] as List;
    expect(out, [
      {'action': 'add', 'group_id': 'g1'},
    ]);
  });

  test('ubah kategori topik lemma: diff add/remove', () {
    expect(
      buildChangeCategories(
        originalIds: {'a', 'b'},
        selectedIds: {'a', 'b'},
      ),
      isNull,
    );
    expect(
      buildChangeCategories(
        originalIds: {'a'},
        selectedIds: {'a', 'b'},
      ),
      {
        'category_ids_to_add': ['b'],
      },
    );
    expect(
      buildChangeCategories(
        originalIds: {'a', 'b'},
        selectedIds: {'b'},
      ),
      {
        'category_ids_to_remove': ['a'],
      },
    );
    expect(
      buildChangeCategories(
        originalIds: {'a'},
        selectedIds: {'b'},
      ),
      {
        'category_ids_to_add': ['b'],
        'category_ids_to_remove': ['a'],
      },
    );
    expect(SuggestCategory.changeCategories.code, 'change_categories');
  });

  test('usulan yang bisa dikoreksi di tinjau mobile', () {
    expect(
      reviewCorrectableCategory('change_meaning'),
      SuggestCategory.changeMeaning,
    );
    expect(
      reviewCorrectableCategory('change_usage_labels'),
      SuggestCategory.changeUsageLabels,
    );
    // Relasi, varian, kelompok, dan foto tetap Setujui/Tolak di mobile.
    expect(reviewCorrectableCategory('synonym'), isNull);
    expect(reviewCorrectableCategory('change_photo'), isNull);
    expect(reviewCorrectableCategory('spelling_variant'), isNull);
    expect(reviewCorrectableCategory('unknown'), isNull);
  });

  test('buildAddMeaning: definisi kosong dikirim "-" (#491)', () {
    final body = buildAddMeaning(
      wordClassId: null,
      definition: '  ',
      padanan: 'makan',
      padananLanguageId: 'lang1',
    );
    final m = (body!['meanings'] as List).single as Map<String, dynamic>;
    expect(m['definition'], '-');
    expect(m['translations'], isNotEmpty);
    expect(
      buildAddMeaning(
        wordClassId: null,
        definition: '',
        padanan: '',
        padananLanguageId: null,
      ),
      isNull,
    );
  });
}
