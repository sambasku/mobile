import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../domain/entities/public_profile.dart';
import '../../domain/failures/user_profile_failure.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/user_profile_remote_datasource.dart';
import '../models/public_profile_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/models/speaker_status.dart';
import '../../../../core/network/api_error_text.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl(this._remoteDatasource);

  final UserProfileRemoteDatasource _remoteDatasource;

  @override
  Future<Either<UserProfileFailure, PublicProfile>> getByUsername(
    String username,
  ) async {
    try {
      final response = await _remoteDatasource.getByUsername(username);
      if (response.success == false || response.data == null) {
        return Either.left(
          UserProfileFailure(
            response.message ?? l10n.profileLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(_mapProfile(response.data!));
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(UserProfileFailure(unexpectedErrorText(error, stack)));
    }
  }

  @override
  Future<
    Either<
      UserProfileFailure,
      ({List<PublicActivityItem> items, String? nextCursor})
    >
  >
  getActivity(
    String username, {
    String? kind,
    String? exploreType,
    int? limit,
    String? cursor,
  }) async {
    try {
      final response = await _remoteDatasource.getActivity(
        username,
        kind: kind,
        exploreType: exploreType,
        limit: limit,
        cursor: cursor,
      );
      if (response.success == false || response.data == null) {
        return Either.left(
          UserProfileFailure(
            response.message ?? l10n.profileActivityLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      final meta = response.data!.meta;
      return Either.right((
        items: response.data!.items.map(_mapActivity).toList(growable: false),
        nextCursor: meta?.nextCursor,
      ));
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(UserProfileFailure(unexpectedErrorText(error, stack)));
    }
  }

  PublicProfile _mapProfile(PublicProfileDto dto) => PublicProfile(
    userId: dto.userId,
    username: dto.username,
    displayName: (dto.displayName == null || dto.displayName!.trim().isEmpty)
        ? dto.username
        : dto.displayName!,
    bio: dto.bio,
    speakerStatus: SpeakerStatus.tryParse(dto.speakerStatus),
    role: dto.role,
    isVerifier: dto.isVerifier,
    isSponsor: dto.isSponsor,
    sponsorTier: dto.sponsorTier,
    displayedRoleBadge: dto.displayedRoleBadge,
    joinedAt: dto.joinedAt,
    contributionsApproved: dto.stats.contributionsApproved,
    wordsApproved: dto.stats.wordsApproved,
    correctionsApproved: dto.stats.correctionsApproved,
    verificationsDone: dto.stats.verificationsDone,
    commentsPublished: dto.stats.commentsPublished,
    avatarUrl: dto.avatarUrl,
    activeBorderUrl: dto.activeBorderUrl,
    activeBorderAssetKind: dto.activeBorderAssetKind,
    isFollowing: dto.isFollowing,
    followersCount: dto.followersCount,
    followingCount: dto.followingCount,
    notifyBekesah: dto.notifyBekesah,
    leveling: dto.leveling == null
        ? null
        : PublicProfileLeveling(
            points: dto.leveling!.points,
            level: dto.leveling!.level,
            nextLevelPoints: dto.leveling!.nextLevelPoints,
            titleCode: dto.leveling!.titleCode,
            exploration: dto.leveling!.exploration,
            accuracy: dto.leveling!.accuracy,
            depth: dto.leveling!.depth,
            streakDays: dto.leveling!.streakDays,
            streakActiveToday: dto.leveling!.streakActiveToday,
          ),
  );

  PublicActivityItem _mapActivity(PublicActivityItemDto dto) =>
      PublicActivityItem(
        id: dto.id,
        kind: dto.kind,
        occurredAt: dto.occurredAt,
        summary: dto.summary,
        wordId: dto.wordId,
        targetType: dto.targetType,
        lemma: dto.lemma,
        visibility: dto.visibility,
        previewImageUrl: dto.previewImageUrl,
        mode: dto.mode,
      );

  @override
  Future<Either<UserProfileFailure, List<MentionSuggestion>>> suggestMentions(
    String query,
  ) async {
    try {
      final response = await _remoteDatasource.suggestMentions(query);
      if (response.success == false || response.data == null) {
        return Either.left(
          UserProfileFailure(
            response.message ?? l10n.userProfileMentionFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(
        response.data!.items
            .map(
              (dto) => MentionSuggestion(
                id: dto.id,
                username: dto.username,
                displayName: dto.displayName,
                avatarUrl: dto.avatarUrl,
              ),
            )
            .toList(growable: false),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(UserProfileFailure(unexpectedErrorText(error, stack)));
    }
  }

  UserProfileFailure _mapDio(DioException error) {
    final code = error.apiCode;
    return UserProfileFailure(
      code == 'USER_NOT_FOUND'
          ? 'Pengguna tidak ditemukan'
          : error.errorText(error.statusText() ?? l10n.userProfileGenericError),
      errorCode: code,
    );
  }
}
