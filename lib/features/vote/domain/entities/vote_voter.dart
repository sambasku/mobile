/// Satu pemilih pada satu target (GET /api/v1/votes/voters).
class VoteVoter {
  const VoteVoter({
    required this.id,
    required this.value,
    this.username,
    this.displayName,
    this.avatarUrl,
  });

  final String id;
  final String? username;
  final String? displayName;
  final String? avatarUrl;

  /// 1 = sudah pas, -1 = perlu dicek ulang.
  final int value;
}

class VoteVotersPage {
  const VoteVotersPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<VoteVoter> items;
  final String? nextCursor;
  final bool hasMore;
}
