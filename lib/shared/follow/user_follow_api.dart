import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/l10n.dart';
import '../../core/network/network_providers.dart';

class UserFollowFailure implements Exception {
  const UserFollowFailure(this.message, {this.errorCode});

  final String message;
  final String? errorCode;

  @override
  String toString() => message;
}

class UserFollowApi {
  UserFollowApi(this._dio);
  final Dio _dio;

  Future<void> follow(String username) async {
    try {
      await _dio.post<Map<String, dynamic>>(_path(username));
    } on DioException catch (error) {
      throw _failure(error, l10n.profileFollowFailed);
    }
  }

  Future<void> unfollow(String username) async {
    try {
      await _dio.delete<Map<String, dynamic>>(_path(username));
    } on DioException catch (error) {
      throw _failure(error, l10n.profileUnfollowFailed);
    }
  }

  Future<void> updateNotify(String username, bool notifyBekesah) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        _path(username),
        data: {'notify_bekesah': notifyBekesah},
      );
    } on DioException catch (error) {
      throw _failure(error, l10n.profileFollowNotifyFailed);
    }
  }

  String _path(String username) =>
      '/api/v1/users/${Uri.encodeComponent(username)}/follow';

  UserFollowFailure _failure(DioException error, String fallback) {
    final data = error.response?.data;
    final msg = data is Map ? data['message'] : null;
    final code = data is Map ? data['error_code'] : null;
    return UserFollowFailure(
      msg is String && msg.isNotEmpty ? msg : fallback,
      errorCode: code is String && code.isNotEmpty ? code : null,
    );
  }
}

final userFollowApiProvider = Provider<UserFollowApi>(
  (ref) => UserFollowApi(ref.watch(dioProvider)),
);
