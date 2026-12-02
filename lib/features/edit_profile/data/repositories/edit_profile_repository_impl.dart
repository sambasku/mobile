import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/my_profile.dart';
import '../../domain/entities/username_availability.dart';
import '../../domain/entities/username_history_item.dart';
import '../../domain/failures/edit_profile_failure.dart';
import '../../domain/repositories/edit_profile_repository.dart';
import '../datasources/edit_profile_remote_datasource.dart';
import '../models/my_profile_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/models/speaker_status.dart';

class EditProfileRepositoryImpl implements EditProfileRepository {
  EditProfileRepositoryImpl(this._remote);

  final EditProfileRemoteDatasource _remote;

  @override
  Future<Either<EditProfileFailure, MyProfile>> getMyProfile() async {
    try {
      final response = await _remote.getMyProfile();
      if (response.success == false || response.data == null) {
        return Either.left(
          EditProfileFailure(
            response.message ?? l10n.profileLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(_map(response.data!));
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      return Either.left(EditProfileFailure(error.toString()));
    }
  }

  @override
  Future<Either<EditProfileFailure, UsernameAvailability>>
      checkUsernameAvailability(String username) async {
    try {
      final response = await _remote.checkUsernameAvailability(username);
      if (response.success == false || response.data == null) {
        return Either.left(
          EditProfileFailure(
            response.message ?? l10n.profileUsernameCheckFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      final data = response.data!;
      return Either.right(
        UsernameAvailability(
          username: data.username,
          status: usernameAvailabilityFromWire(data.status),
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      return Either.left(EditProfileFailure(error.toString()));
    }
  }

  @override
  Future<Either<EditProfileFailure, List<UsernameHistoryItem>>>
      getUsernameHistory() async {
    try {
      final response = await _remote.getUsernameHistory();
      if (response.success == false || response.data == null) {
        return Either.left(
          EditProfileFailure(
            response.message ?? l10n.profileUsernameHistoryLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      final items = response.data!.items
          .map(
            (item) => UsernameHistoryItem(
              oldUsername: item.oldUsername,
              newUsername: item.newUsername,
              changedAt: DateTime.tryParse(item.changedAt) ?? DateTime.fromMillisecondsSinceEpoch(0),
              holdUntil: DateTime.tryParse(item.holdUntil) ?? DateTime.fromMillisecondsSinceEpoch(0),
              canReclaim: item.canReclaim,
            ),
          )
          .toList();
      return Either.right(items);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      return Either.left(EditProfileFailure(error.toString()));
    }
  }

  @override
  Future<Either<EditProfileFailure, MyProfile>> updateMyProfile({
    String? username,
    String? displayName,
    String? bio,
    String? speakerStatus,
    String? regionId,
    String? villageId,
    bool? hasReadContributionGuide,
    bool? notifyStreakReminder,
    bool? notifyLevelUp,
    String? displayedRoleBadge,
  }) async {
    try {
      final response = await _remote.updateMyProfile(
        UpdateMyProfileRequestDto(
          username: username,
          displayName: displayName,
          bio: bio,
          speakerStatus: speakerStatus,
          regionId: regionId,
          villageId: villageId,
          hasReadContributionGuide: hasReadContributionGuide,
          notifyStreakReminder: notifyStreakReminder,
          notifyLevelUp: notifyLevelUp,
          displayedRoleBadge: displayedRoleBadge,
        ),
      );
      if (response.success == false || response.data == null) {
        return Either.left(
          EditProfileFailure(
            response.message ?? l10n.editProfileSaveFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(_map(response.data!));
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error) {
      return Either.left(EditProfileFailure(error.toString()));
    }
  }

  MyProfile _map(MyProfileDto dto) => MyProfile(
    username: dto.username,
    displayName: dto.displayName,
    bio: dto.bio,
    speakerStatus: SpeakerStatus.tryParse(dto.speakerStatus),
    regionId: dto.regionId,
    villageId: dto.villageId,
    avatarUrl: dto.avatarUrl,
    hasReadContributionGuide: dto.hasReadContributionGuide,
    requiresConsent: dto.requiresConsent,
    notifyStreakReminder: dto.notifyStreakReminder,
    notifyLevelUp: dto.notifyLevelUp,
    isVerifier: dto.isVerifier,
    isSponsor: dto.isSponsor,
    sponsorTier: dto.sponsorTier,
    displayedRoleBadge: dto.displayedRoleBadge,
    usernameChangedAt: _parseIso(dto.usernameChangedAt),
    usernameChangeAllowedAt: _parseIso(dto.usernameChangeAllowedAt),
    usernameChangeCooldownDays: dto.usernameChangeCooldownDays,
    phone: dto.phone,
  );

  DateTime? _parseIso(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  EditProfileFailure _mapDio(DioException error) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final message = data['message'];
      final code = data['error_code'];
      if (message is String && message.isNotEmpty) {
        return EditProfileFailure(
          message,
          errorCode: code is String ? code : null,
        );
      }
    }
    return EditProfileFailure(switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'Server lama merespons. Coba lagi dalam beberapa saat.',
      DioExceptionType.connectionError =>
        'Gagal terhubung ke server. Coba lagi dalam beberapa saat.',
      _ => 'Terjadi kesalahan, coba lagi',
    });
  }
}
