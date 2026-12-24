import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/models/api_response.dart';
import 'package:sambasku_mobile/features/dictionary/data/datasources/dictionary_remote_datasource.dart';
import 'package:sambasku_mobile/features/dictionary/data/models/word_summary_dto.dart';
import 'package:sambasku_mobile/features/dictionary/data/repositories/dictionary_repository_impl.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_summary.dart';

class _FakeRemoteDatasource implements DictionaryRemoteDatasource {
  _FakeRemoteDatasource(this._item);

  final WordSummaryDto _item;

  @override
  Future<ApiResponse<List<WordSummaryDto>>> searchWords(
    Map<String, dynamic> query, {
    CancelToken? cancelToken,
  }) async => ApiResponse(success: true, data: [_item]);

  @override
  Future<ApiResponse<List<WordSummaryDto>>> listWords(
    Map<String, dynamic> query, {
    CancelToken? cancelToken,
  }) async => ApiResponse(success: true, data: [_item]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// `is_verified` lemma false = ada makna yang masih menunggu pengecekan.
WordSummaryDto _kemponan({required bool isVerified, String? status}) =>
    WordSummaryDto(
      id: '01TESTWORD0000000000000001',
      lemma: 'kemponan',
      languageId: '01LANGSMB00000000000000001',
      languageCode: 'SBS',
      wordType: 'word',
      status: status ?? 'published',
      isVerified: isVerified,
    );

Future<List<WordSummary>> _searchAndList(
  WordSummaryDto dto, {
  required bool isVerifier,
}) async {
  final repo = DictionaryRepositoryImpl(
    _FakeRemoteDatasource(dto),
    isVerifier: () => isVerifier,
  );
  final search = await repo.searchWords(query: 'kemponan', limit: 20);
  final list = await repo.listWords(q: 'kemponan', limit: 20);
  return [
    search.getOrElse((l) => fail(l.message)).items.single,
    list.getOrElse((l) => fail(l.message)).items.single,
  ];
}

void main() {
  group('ikon status daftar kata bermakna campuran', () {
    test('pembaca umum: tampil terverifikasi, status lemma tetap', () async {
      final items = await _searchAndList(
        _kemponan(isVerified: false),
        isVerifier: false,
      );
      expect(items.map((w) => w.showsAsVerified), everyElement(isTrue));
      expect(items.map((w) => w.isVerified), everyElement(isFalse));
    });

    test('verifikator: tetap menunggu pengecekan', () async {
      final items = await _searchAndList(
        _kemponan(isVerified: false),
        isVerifier: true,
      );
      expect(items.map((w) => w.showsAsVerified), everyElement(isFalse));
    });

    test('semua makna terverifikasi: centang untuk semua peran', () async {
      for (final isVerifier in [true, false]) {
        final items = await _searchAndList(
          _kemponan(isVerified: true),
          isVerifier: isVerifier,
        );
        expect(items.map((w) => w.showsAsVerified), everyElement(isTrue));
      }
    });

    test('kata pending_review tidak pernah tampil terverifikasi', () async {
      final items = await _searchAndList(
        _kemponan(isVerified: false, status: 'pending_review'),
        isVerifier: false,
      );
      expect(items.map((w) => w.showsAsVerified), everyElement(isFalse));
    });
  });
}
