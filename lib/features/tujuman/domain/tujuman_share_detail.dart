/// Detail share kemenangan Tujuman (`GET /api/v1/tujuman/shares/:id`, #488/#525).
class TujumanShareDetail {
  const TujumanShareDetail({
    required this.id,
    required this.copy,
    required this.isDaily,
    this.caption,
    this.imageUrl,
    this.occurredAt,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
  });

  final String id;
  final String copy;
  final bool isDaily;
  final String? caption;
  final String? imageUrl;
  final DateTime? occurredAt;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;

  factory TujumanShareDetail.fromJson(Map<String, dynamic> json) {
    final actor = json['actor'];
    final a = actor is Map ? Map<String, dynamic>.from(actor) : const {};
    return TujumanShareDetail(
      id: json['id'] as String? ?? '',
      copy: json['copy'] as String? ?? '',
      isDaily: json['mode'] != 'practice',
      caption: json['caption'] as String?,
      imageUrl: json['image_url'] as String?,
      occurredAt: DateTime.tryParse(json['occurred_at'] as String? ?? ''),
      username: a['username'] as String?,
      displayName: a['display_name'] as String?,
      avatarUrl: a['avatar_url'] as String?,
      isVerifier: a['is_verifier'] == true,
      isSponsor: a['is_sponsor'] == true,
      sponsorTier: a['sponsor_tier'] as String?,
      displayedRoleBadge: a['displayed_role_badge'] as String?,
    );
  }
}
