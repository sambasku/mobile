import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/models/api_response.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/failures/achievement_failure.dart';
import '../../domain/repositories/achievement_repository.dart';
import '../datasources/achievement_remote_datasource.dart';
import '../models/achievement_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

class AchievementRepositoryImpl implements AchievementRepository {
  AchievementRepositoryImpl(this._remote);

  final AchievementRemoteDatasource _remote;

  @override
  Future<Either<AchievementFailure, List<Achievement>>> listCatalog({
    String? rewardType,
    String? category,
  }) => _guard(
    () => _remote.listCatalog(
      rewardType: rewardType,
      category: category,
      limit: 50,
    ),
  );

  @override
  Future<Either<AchievementFailure, List<Achievement>>> listByUsername(
    String username,
  ) => _guard(
    () => _remote.listByUsername(username),
    treatListedAsOwned: true,
  );

  @override
  Future<Either<AchievementFailure, List<Achievement>>> listMine({
    String? rewardType,
    String? category,
  }) => _guard(
    () =>
        _remote.listMine(rewardType: rewardType, category: category, limit: 50),
  );

  @override
  Future<Either<AchievementFailure, String?>> setBorder(String? awardId) async {
    try {
      final response = await _remote.setBorder(
        SetBorderRequestDto(borderId: awardId),
      );
      if (response.success == false || response.data == null) {
        return Either.left(
          AchievementFailure(
            response.message ?? l10n.achievementBorderSaveFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(response.data!.activeBorderId);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(AchievementFailure(unexpectedErrorText(error, stack)));
    }
  }

  Future<Either<AchievementFailure, List<Achievement>>> _guard(
    Future<ApiResponse<AchievementListDto>> Function() call, {
    bool treatListedAsOwned = false,
  }) async {
    try {
      final response = await call();
      if (response.success == false || response.data == null) {
        return Either.left(
          AchievementFailure(
            response.message ?? l10n.achievementLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(
        response.data!.items
            .map(
              (dto) => _mapAchievement(
                dto,
                treatListedAsOwned: treatListedAsOwned,
              ),
            )
            .toList(growable: false),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(AchievementFailure(unexpectedErrorText(error, stack)));
    }
  }

  Achievement _mapAchievement(
    AchievementDto dto, {
    bool treatListedAsOwned = false,
  }) =>
      Achievement(
    id: dto.id,
    code: dto.code,
    title: dto.title,
    description: dto.description,
    category: dto.category,
    rewardType: dto.rewardType,
    badgeUrl: dto.badgeUrl,
    badgeAssetKind: dto.badgeAssetKind,
    family: dto.family,
    level: dto.level,
    isActive: dto.isActive,
    userAchievementId: dto.userAchievementId ??
        (treatListedAsOwned ? dto.id : null),
    awardedAt: dto.awardedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(dto.awardedAt! * 1000),
    isActiveBorder: dto.isActiveBorder,
    progress: dto.progress == null
        ? null
        : AchievementProgress(
            current: dto.progress!.current,
            target: dto.progress!.target,
          ),
    repeatCount: dto.repeatCount,
  );

  AchievementFailure _mapDio(DioException error) => AchievementFailure(
    error.errorText(l10n.commonGenericError),
    errorCode: error.apiCode,
  );
}
