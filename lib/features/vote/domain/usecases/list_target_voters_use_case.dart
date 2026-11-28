import 'package:fpdart/fpdart.dart';

import '../entities/vote_target.dart';
import '../entities/vote_voter.dart';
import '../failures/vote_failure.dart';
import '../repositories/vote_repository.dart';

/// Daftar pemilih satu target. Publik, tanpa login.
class ListTargetVotersUseCase {
  const ListTargetVotersUseCase(this._repository);

  final VoteRepository _repository;

  Future<Either<VoteFailure, VoteVotersPage>> call(
    VoteTarget target, {
    int limit = 20,
    String? cursor,
  }) {
    return _repository.listVoters(target, limit: limit, cursor: cursor);
  }
}
