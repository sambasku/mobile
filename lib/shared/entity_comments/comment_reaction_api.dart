import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_providers.dart';
import '../../features/jinye/domain/jinye_models.dart' show JinyeReactionSummary;
import 'entity_comment.dart';

class CommentReactionApi {
  CommentReactionApi(this._dio);

  final Dio _dio;
  static const _base = '/api/v1/comment-reactions';

  String _path(String targetType, String id) =>
      '$_base/${Uri.encodeComponent(targetType)}/${Uri.encodeComponent(id)}';

  Future<JinyeReactionSummary> getSummary({
    required String targetType,
    required String id,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(_path(targetType, id));
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw StateError('Data reaksi komentar tidak lengkap');
    }
    return JinyeReactionSummary.fromJson(data);
  }

  Future<JinyeReactionSummary> setReaction({
    required String targetType,
    required String id,
    required String kind,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      _path(targetType, id),
      data: {'kind': kind},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw StateError('Data reaksi komentar tidak lengkap');
    }
    return JinyeReactionSummary.fromJson(data);
  }

  Future<JinyeReactionSummary> clearReaction({
    required String targetType,
    required String id,
  }) async {
    final res = await _dio.delete<Map<String, dynamic>>(_path(targetType, id));
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw StateError('Data reaksi komentar tidak lengkap');
    }
    return JinyeReactionSummary.fromJson(data);
  }

  /// Batch summaries. Key map = `targetType:id`.
  Future<Map<String, JinyeReactionSummary>> batchSummaries(
    List<({String targetType, String id})> targets,
  ) async {
    if (targets.isEmpty) return {};
    final q = targets
        .map((t) => '${t.targetType}:${t.id}')
        .toSet()
        .take(50)
        .join(',');
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/batch',
      queryParameters: {'targets': q},
    );
    final data = res.data?['data'];
    final out = <String, JinyeReactionSummary>{};
    if (data is! List) return out;
    for (final row in data) {
      if (row is! Map<String, dynamic>) continue;
      final type = row['target_type'] as String?;
      final id = row['target_id'] as String?;
      if (type == null || id == null) continue;
      out['$type:$id'] = JinyeReactionSummary.fromJson(row);
    }
    return out;
  }
}

final commentReactionApiProvider = Provider<CommentReactionApi>((ref) {
  return CommentReactionApi(ref.watch(dioProvider));
});

extension EntityCommentReactionTargetX on EntityCommentTarget {
  /// Wire `target_type` untuk `/api/v1/comment-reactions`.
  String get reactionTargetType => voteTargetType;
}
