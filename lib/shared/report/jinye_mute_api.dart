import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/l10n.dart';
import '../../core/network/network_providers.dart';

class JinyeMuteFailure implements Exception {
  const JinyeMuteFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class MutedJinyeUser {
  const MutedJinyeUser({
    required this.userId,
    required this.createdAt,
    this.username,
    this.displayName,
    this.avatarUrl,
  });

  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String createdAt;

  factory MutedJinyeUser.fromJson(Map<String, dynamic> json) {
    return MutedJinyeUser(
      userId: json['user_id']?.toString() ?? '',
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class MutedJinyeUsersPage {
  const MutedJinyeUsersPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<MutedJinyeUser> items;
  final bool hasMore;
  final String? nextCursor;
}

class JinyeMuteApi {
  JinyeMuteApi(this._dio);
  final Dio _dio;
  static const _base = '/api/v1/users/me/jinye-mutes';

  Future<MutedJinyeUsersPage> list({int limit = 20, String? cursor}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _base,
        queryParameters: {
          'limit': limit,
          'cursor': ?cursor,
        },
      );
      final data = res.data?['data'];
      final meta = res.data?['meta'];
      if (data is! List) {
        throw JinyeMuteFailure(l10n.jinyeMuteListFailed);
      }
      return MutedJinyeUsersPage(
        items: data
            .whereType<Map<String, dynamic>>()
            .map(MutedJinyeUser.fromJson)
            .toList(growable: false),
        hasMore: meta is Map && meta['has_more'] == true,
        nextCursor: meta is Map ? meta['next_cursor'] as String? : null,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw JinyeMuteFailure(
        msg is String && msg.isNotEmpty
            ? msg
            : l10n.jinyeMuteListFailed,
      );
    }
  }

  Future<void> mute(String userId) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _base,
        data: {'user_id': userId},
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw JinyeMuteFailure(
        msg is String && msg.isNotEmpty ? msg : l10n.jinyeMuteFailed,
      );
    }
  }

  Future<void> unmute(String userId) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(userId)}',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw JinyeMuteFailure(
        msg is String && msg.isNotEmpty ? msg : l10n.jinyeUnmuteFailed,
      );
    }
  }
}

final jinyeMuteApiProvider = Provider<JinyeMuteApi>(
  (ref) => JinyeMuteApi(ref.watch(dioProvider)),
);
