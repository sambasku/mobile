/// Satu lencana peran di samping nama publik.
enum RoleBadgeKind { verifier, sponsor }

/// Default: sponsor > verifier. [displayedRoleBadge] override bila valid.
RoleBadgeKind? effectiveRoleBadge({
  required bool isVerifier,
  required bool isSponsor,
  String? displayedRoleBadge,
}) {
  final allowed = <String>{
    if (isSponsor) 'sponsor',
    if (isVerifier) 'verifier',
  };
  final pref = displayedRoleBadge?.trim();
  if (pref != null && allowed.contains(pref)) {
    return pref == 'sponsor' ? RoleBadgeKind.sponsor : RoleBadgeKind.verifier;
  }
  if (isSponsor) return RoleBadgeKind.sponsor;
  if (isVerifier) return RoleBadgeKind.verifier;
  return null;
}
