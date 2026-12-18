import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/l10n.dart';
import '../../core/network/network_providers.dart';
import '../../features/report_bug/domain/bug_report_models.dart';

/// Target `POST /api/v1/content-reports` (bukan jinye/pantun/word khusus).
abstract final class ContentReportTargetType {
  static const comment = 'comment';
  static const placeComment = 'place_comment';
  static const eventComment = 'event_comment';
  static const karyaComment = 'karya_comment';
  static const usahaComment = 'usaha_comment';
  static const cuisineComment = 'cuisine_comment';
  static const photoComment = 'photo_comment';
  static const discussion = 'discussion';
  static const chatMessage = 'chat_message';
  static const user = 'user';
  static const voiceParticipant = 'voice_participant';
}

class ContentReportFailure implements Exception {
  const ContentReportFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

class ContentReportApi {
  ContentReportApi(this._dio);
  final Dio _dio;
  static const _base = '/api/v1/content-reports';

  Future<UploadCredentials> getUploadToken() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/upload-token',
      queryParameters: {'folder': '/content-reports'},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw const ContentReportFailure('Kredensial upload tidak lengkap');
    }
    return UploadCredentials.fromJson(data);
  }

  Future<void> submit({
    required String targetType,
    required String targetId,
    required String reasonCode,
    String? note,
    List<BugReportImageRef> evidenceImages = const [],
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        _base,
        data: {
          'target_type': targetType,
          'target_id': targetId,
          'reason_code': reasonCode,
          'note': ?note,
          if (evidenceImages.isNotEmpty)
            'evidence_images': evidenceImages.map((e) => e.toJson()).toList(),
        },
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final msg = data is Map ? data['message'] : null;
      throw ContentReportFailure(
        msg is String && msg.isNotEmpty
            ? msg
            : l10n.contentReportFailed,
      );
    }
  }
}

final contentReportApiProvider = Provider<ContentReportApi>(
  (ref) => ContentReportApi(ref.watch(dioProvider)),
);
