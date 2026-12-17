/// Detail share kemenangan Tujuman (`GET /api/v1/tujuman/shares/:id`, #488).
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
    );
  }
}
