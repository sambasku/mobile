import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/l10n.dart';
import '../../core/network/network_providers.dart';

class UserBlockFailure implements Exception {
  const UserBlockFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class BlockedUser {
  const BlockedUser({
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

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      userId: json['user_id']?.toString() ?? '',
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class BlockedUsersPage {
  const BlockedUsersPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<BlockedUser> items;
  final bool hasMore;
  final String? nextCursor;
}

class UserBlockApi {
  UserBlockApi(this._dio);
  final Dio _dio;
  static const _base = '/api/v1/users/me/blocks';

  Future<BlockedUsersPage> list({int limit = 20, String? cursor}) async {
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
        throw UserBlockFailure(l10n.userBlockListFailed);
      }
      return BlockedUsersPage(
        items: data
            .whereType<Map<String, dynamic>>()
            .map(BlockedUser.fromJson)
            .toList(growable: false),
        hasMore: meta is Map && meta['has_more'] == true,
        nextCursor: meta is Map ? meta['next_cursor'] as String? : null,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw UserBlockFailure(
        msg is String && msg.isNotEmpty
            ? msg
            : l10n.userBlockListFailed,
      );
    }
  }

  Future<void> block(String userId) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _base,
        data: {'user_id': userId},
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw UserBlockFailure(
        msg is String && msg.isNotEmpty ? msg : l10n.userBlockFailed,
      );
    }
  }

  Future<void> unblock(String userId) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(userId)}',
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw UserBlockFailure(
        msg is String && msg.isNotEmpty ? msg : l10n.userUnblockFailed,
      );
    }
  }
}

final userBlockApiProvider = Provider<UserBlockApi>(
  (ref) => UserBlockApi(ref.watch(dioProvider)),
);
