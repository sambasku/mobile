import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../domain/entities/search_miss.dart';
import '../../domain/failures/search_miss_failure.dart';
import '../../domain/repositories/search_miss_repository.dart';
import '../datasources/search_miss_remote_datasource.dart';
import '../models/search_miss_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

class SearchMissRepositoryImpl implements SearchMissRepository {
  SearchMissRepositoryImpl(this._remoteDatasource);

  final SearchMissRemoteDatasource _remoteDatasource;

  @override
  Future<Either<SearchMissFailure, List<SearchMiss>>> listSearchMisses({
    required int limit,
  }) async {
    try {
      final response = await _remoteDatasource.listSearchMisses({
        'limit': limit,
      });

      if (response.success == false) {
        return Either.left(
          SearchMissFailure(
            response.message ?? l10n.searchMissPopularLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final data = response.data;
      if (data == null) {
        return Either.left(
          SearchMissFailure(
            response.message ?? l10n.searchMissPopularLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      // Server sudah filter is_visible=true (14-api). Render apa adanya.
      return Either.right(data.map(_toEntity).toList());
    } on DioException catch (error) {
      return Either.left(
        _mapDio(
          error,
          fallback: 'Gagal memuat. Coba lagi dalam beberapa saat.',
        ),
      );
    } catch (error, stack) {
      return Either.left(SearchMissFailure(unexpectedErrorText(error, stack)));
    }
  }

  SearchMiss _toEntity(SearchMissDto dto) => SearchMiss(
    id: dto.id,
    term: dto.term,
    searchIn: dto.searchIn,
    hitCount: dto.hitCount,
    lastSearchedAt: dto.lastSearchedAt,
  );

  SearchMissFailure _mapDio(DioException error, {required String fallback}) =>
      SearchMissFailure(error.errorText(fallback), errorCode: error.apiCode);
}
