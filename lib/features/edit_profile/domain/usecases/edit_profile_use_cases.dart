import 'package:fpdart/fpdart.dart';

import '../entities/my_profile.dart';
import '../entities/username_availability.dart';
import '../entities/username_history_item.dart';
import '../failures/edit_profile_failure.dart';
import '../repositories/edit_profile_repository.dart';

class GetMyProfileUseCase {
  GetMyProfileUseCase(this._repository);

  final EditProfileRepository _repository;

  Future<Either<EditProfileFailure, MyProfile>> call() =>
      _repository.getMyProfile();
}

class CheckUsernameAvailabilityUseCase {
  CheckUsernameAvailabilityUseCase(this._repository);

  final EditProfileRepository _repository;

  Future<Either<EditProfileFailure, UsernameAvailability>> call(
    String username,
  ) =>
      _repository.checkUsernameAvailability(username);
}

class GetUsernameHistoryUseCase {
  GetUsernameHistoryUseCase(this._repository);

  final EditProfileRepository _repository;

  Future<Either<EditProfileFailure, List<UsernameHistoryItem>>> call() =>
      _repository.getUsernameHistory();
}

class UpdateMyProfileUseCase {
  UpdateMyProfileUseCase(this._repository);

  final EditProfileRepository _repository;

  Future<Either<EditProfileFailure, MyProfile>> call({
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
  }) =>
      _repository.updateMyProfile(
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
      );
}
