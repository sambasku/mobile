import 'dart:convert';

/// Metadata participant LiveKit: device gate + kartu publik (opsional).
class VoiceParticipantMetadata {
  const VoiceParticipantMetadata({
    this.deviceId,
    this.avatarUrl,
    this.username,
  });

  final String? deviceId;
  final String? avatarUrl;
  final String? username;
}

VoiceParticipantMetadata? parseVoiceParticipantMetadata(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  try {
    final json = jsonDecode(text);
    if (json is! Map) return null;
    final map = Map<String, dynamic>.from(json);
    String? pickString(Object? v) {
      if (v is! String) return null;
      final t = v.trim();
      return t.isEmpty ? null : t;
    }

    final device = pickString(map['d']) ?? pickString(map['deviceId']);
    final avatar = pickString(map['a']) ?? pickString(map['avatarUrl']);
    final username = pickString(map['u']) ?? pickString(map['username']);
    if (device == null && avatar == null && username == null) return null;
    return VoiceParticipantMetadata(
      deviceId: device,
      avatarUrl: avatar,
      username: username,
    );
  } catch (_) {
    return null;
  }
}

String encodeVoiceParticipantMetadata({
  required String deviceId,
  String? avatarUrl,
  String? username,
}) {
  final map = <String, dynamic>{'d': deviceId.trim()};
  final avatar = avatarUrl?.trim();
  if (avatar != null && avatar.isNotEmpty) {
    map['a'] = avatar;
  }
  final handle = username?.trim();
  if (handle != null && handle.isNotEmpty) {
    map['u'] = handle;
  }
  return jsonEncode(map);
}