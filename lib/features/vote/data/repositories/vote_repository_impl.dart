import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/vote_deck_item.dart';
import '../../domain/entities/vote_target.dart';
import '../../domain/entities/vote_view.dart';
import '../../domain/entities/vote_voter.dart';
import '../../domain/failures/vote_failure.dart';
import '../../domain/repositories/vote_repository.dart';
import '../datasources/vote_remote_datasource.dart';
import '../models/my_vote_dto.dart';
import '../models/vote_count_dto.dart';
import '../models/vote_toggle_request_dto.dart';
import '../../../../core/i18n/l10n.dart';

VoteDeckItem parseVoteDeckItem(Map<String, dynamic> map) {
  return VoteDeckItem(
    // 0101: id = ID makna (target vote), word_id = kata induk.
    id: map['id']?.toString() ?? '',
    wordId: map['word_id']?.toString() ?? '',
    lemma: map['lemma']?.toString() ?? '',
    languageId: map['language_id']?.toString() ?? '',
    languageCode: map['language_code']?.toString() ?? '',
    wordType: map['word_type']?.toString() ?? '',
    status: map['status']?.toString() ?? '',
    isVerified: map['is_verified'] == true,
    approvedAt: map['approved_at']?.toString() ?? '',
    sense: map['sense']?.toString(),
    definition: _parseOptionalText(map['definition']),
    translation: _parseOptionalText(map['translation']),
    contributorUsername: _parseOptionalText(map['contributor_username']),
    contributorDisplayName: _parseOptionalText(map['contributor_display_name']),
    orderIndex: map['order_index'] is int
        ? map['order_index'] as int
        : int.tryParse('${map['order_index']}') ?? 1,
    meaningCount: map['meaning_count'] is int
        ? map['meaning_count'] as int
        : int.tryParse('${map['meaning_count']}') ?? 1,
    wordClass: _parseWordClass(map['word_class']),
    pronunciationValue: _parsePronunciationValue(map['pronunciation_value']),
    hasAudio: map['has_audio'] == true,
    upvotes: map['upvotes'] is int
        ? map['upvotes'] as int
        : int.tryParse('${map['upvotes']}') ?? 0,
    downvotes: map['downvotes'] is int
        ? map['downvotes'] as int
        : int.tryParse('${map['downvotes']}') ?? 0,
  );
}

String? _parsePronunciationValue(Object? raw) => _parseOptionalText(raw);

String? _parseOptionalText(Object? raw) {
  final text = raw?.toString().trim();
  if (text == null || text.isEmpty || text == 'null') return null;
  return text;
}

/// Kelas kata per makna dari wire (`{id, code, name, alias}`); null bila
/// API tidak mengirim (makna belum diisi kelas / versi API lama).
VoteDeckWordClass? _parseWordClass(Object? raw) {
  if (raw is! Map) return null;
  final id = raw['id']?.toString() ?? '';
  if (id.isEmpty) return null;
  final alias = raw['alias']?.toString().trim();
  return VoteDeckWordClass(
    id: id,
    code: raw['code']?.toString() ?? '',
    name: raw['name']?.toString() ?? '',
    alias: (alias == null || alias.isEmpty) ? null : alias,
  );
}

class VoteRepositoryImpl implements VoteRepository {
  VoteRepositoryImpl(this._dio, this._remoteDatasource);

  final Dio _dio;
  final VoteRemoteDatasource _remoteDatasource;

  @override
  Future<Either<VoteFailure, VoteView>> toggle(
    VoteTarget target,
    int value,
  ) async {
    try {
      final response = await _remoteDatasource.toggle(
        VoteToggleRequestDto(
          targetType: target.type,
          targetId: target.id,
          value: value,
        ),
      );

      if (response.success == false || response.data == null) {
        return Either.left(
          VoteFailure(
            response.message ?? l10n.voteToggleFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final dto = response.data!;
      return Either.right(
        VoteView(
          target: VoteTarget(type: dto.targetType, id: dto.targetId),
          upvotes: dto.upvotes,
          downvotes: dto.downvotes,
          myVote: dto.myVote,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      // #109: jangan pakai toString() mentah - hasilnya 'Instance of X'
      // yang tak berguna utk user.
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, Map<String, VoteCounts>>> countMany(
    List<VoteTarget> targets,
  ) async {
    try {
      final response = await _remoteDatasource.getCounts(
        _targetsQuery(targets),
      );

      if (response.success == false) {
        return Either.left(
          VoteFailure(
            response.message ?? l10n.voteCountLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data ?? const <VoteCountDto>[];
      final result = <String, VoteCounts>{};
      for (final dto in items) {
        result['${dto.targetType}:${dto.targetId}'] = VoteCounts(
          upvotes: dto.upvotes,
          downvotes: dto.downvotes,
        );
      }
      return Either.right(result);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      // #109: jangan pakai toString() mentah - hasilnya 'Instance of X'
      // yang tak berguna utk user.
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, Map<String, int>>> myVotes(
    List<VoteTarget> targets,
  ) async {
    try {
      final response = await _remoteDatasource.getMyVotes(
        _targetsQuery(targets),
      );

      if (response.success == false) {
        return Either.left(
          VoteFailure(
            response.message ?? l10n.voteMineLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data ?? const <MyVoteDto>[];
      final result = <String, int>{};
      for (final dto in items) {
        result['${dto.targetType}:${dto.targetId}'] = dto.value;
      }
      return Either.right(result);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      // #109: jangan pakai toString() mentah - hasilnya 'Instance of X'
      // yang tak berguna utk user.
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, VoteDeckPage>> getDeck({
    int limit = 10,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/votes/deck',
        queryParameters: {
          'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      final data = body['data'];
      final meta = body['meta'];
      final items = <VoteDeckItem>[];
      if (data is List) {
        for (final raw in data.whereType<Map>()) {
          items.add(parseVoteDeckItem(Map<String, dynamic>.from(raw)));
        }
      }
      return Either.right(
        VoteDeckPage(
          items: items,
          nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
          hasMore: meta is Map && meta['has_more'] == true,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      // #109: jangan pakai toString() mentah - hasilnya 'Instance of X'
      // yang tak berguna utk user.
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, VoteDeckPage>> getCheckDeck({
    int limit = 20,
    String? cursor,
    String? q,
    bool randomize = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/votes/check-deck',
        queryParameters: {
          'limit': limit,
          'randomize': randomize,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      final data = body['data'];
      final meta = body['meta'];
      final items = <VoteDeckItem>[];
      if (data is List) {
        for (final raw in data.whereType<Map>()) {
          items.add(parseVoteDeckItem(Map<String, dynamic>.from(raw)));
        }
      }
      return Either.right(
        VoteDeckPage(
          items: items,
          nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
          hasMore: meta is Map && meta['has_more'] == true,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, Unit>> skipMeaning(String meaningId) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/votes/skips',
        data: {'meaning_id': meaningId},
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      // #109: jangan pakai toString() mentah - hasilnya 'Instance of X'
      // yang tak berguna utk user.
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, Unit>> unskipMeaning(String meaningId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/api/v1/votes/skips/$meaningId');
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      // #109: jangan pakai toString() mentah - hasilnya 'Instance of X'
      // yang tak berguna utk user.
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  @override
  Future<Either<VoteFailure, VoteVotersPage>> listVoters(
    VoteTarget target, {
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/votes/voters',
        queryParameters: {
          'target_type': target.type,
          'target_id': target.id,
          'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      if (body['success'] == false) {
        final message = body['message'];
        return Either.left(
          VoteFailure(
            message is String && message.isNotEmpty
                ? message
                : l10n.voteVotersLoadFailed,
            errorCode: body['error_code'] as String?,
          ),
        );
      }
      final data = body['data'];
      final meta = body['meta'];
      final items = <VoteVoter>[];
      if (data is List) {
        for (final raw in data.whereType<Map>()) {
          final map = Map<String, dynamic>.from(raw);
          final value = map['value'];
          items.add(
            VoteVoter(
              id: map['id']?.toString() ?? '',
              username: _parseOptionalText(map['username']),
              displayName: _parseOptionalText(map['display_name']),
              avatarUrl: _parseOptionalText(map['avatar_url']),
              value: value == -1 ? -1 : 1,
            ),
          );
        }
      }
      final next = meta is Map ? meta['next_cursor']?.toString() : null;
      return Either.right(
        VoteVotersPage(
          items: items,
          nextCursor: (next == null || next.isEmpty || next == 'null')
              ? null
              : next,
          hasMore: meta is Map && meta['has_more'] == true,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      return Either.left(const VoteFailure('Terjadi kesalahan'));
    }
  }

  /// Query param `targets` = daftar "type:id" dipisah koma (max 50 pasang,
  /// validator backend yang menegakkan).
  Map<String, dynamic> _targetsQuery(List<VoteTarget> targets) => {
    'targets': targets.map((t) => '${t.type}:${t.id}').join(','),
  };

  VoteFailure _mapDio(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final code = data['error_code'] as String?;
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        final proper = code == 'VOTE_TARGET_NOT_FOUND'
            ? 'Target vote tidak ditemukan atau sudah dihapus'
            : message;
        return VoteFailure(proper, errorCode: code);
      }
      final fallback = _fallbackForStatus(error.response?.statusCode, code);
      return VoteFailure(fallback, errorCode: code);
    }
    return VoteFailure(_fallbackForStatus(error.response?.statusCode, null));
  }

  String _fallbackForStatus(int? statusCode, String? errorCode) {
    if (statusCode == 429 || errorCode == 'RATE_LIMITED') {
      return l10n.voteRateLimited;
    }
    if (statusCode == 401) {
      return 'Sesi berakhir, silakan masuk kembali';
    }
    if (statusCode != null && statusCode >= 500) {
      return l10n.commonServerError;
    }
    return l10n.voteGenericError;
  }
}
