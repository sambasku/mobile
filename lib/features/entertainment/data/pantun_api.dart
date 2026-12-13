import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../core/network/network_providers.dart';
import '../../jinye/domain/jinye_models.dart' show JinyeReactionSummary;
import '../domain/pantun_models.dart';

class PantunApi {
  PantunApi(this._dio);
  final Dio _dio;
  static const _base = '/api/v1/pantuns';

  Future<PantunPage> listPublished({
    int limit = 20,
    String? cursor,
    String? categoryId,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: {
        'limit': limit,
        'cursor': ?cursor,
        'category_id': ?categoryId,
      },
    );
    return _pageFromJson(res.data);
  }

  Future<PantunDetail> getDetail(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw const PantunFailure('Data pantun tidak lengkap');
    }
    final replies = (data['replies'] as List? ?? [])
        .map((e) => Pantun.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    data.remove('replies');
    return PantunDetail(Pantun.fromJson(data), replies);
  }

  /// Cari isi pantun + balasan. Hasil balasan bawa `parentId` terisi.
  Future<List<Pantun>> search(String q, {int limit = 20}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/search',
      queryParameters: {'q': q, 'limit': limit},
    );
    final data = res.data?['data'];
    if (data is! List) {
      throw const PantunFailure('Data hasil pencarian tidak lengkap');
    }
    return data
        .map((e) => Pantun.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Pantun> create({
    required List<String> lines,

    /// Null = server deteksi sendiri (ABAB lalu AAAA).
    String? rhymeScheme,
    String? categoryId,
    String? language,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      _base,
      data: {
        'lines': lines,
        'rhyme_scheme': ?rhymeScheme,
        'category_id': ?categoryId,
        'language': ?language,
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw const PantunFailure('Data pantun tidak lengkap');
    }
    return Pantun.fromJson(data);
  }

  /// Kirim pantun teks + bacaan suara (multipart; durasi 10-60s).
  Future<Pantun> createWithAudio({
    required List<String> lines,
    required File audioFile,
    required int durationMs,
    String? rhymeScheme,
    String? categoryId,
    String? language,
  }) async {
    try {
      final form = await _audioForm(
        lines: lines,
        audioFile: audioFile,
        durationMs: durationMs,
        rhymeScheme: rhymeScheme,
        categoryId: categoryId,
        language: language,
      );
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/audio',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const PantunFailure('Data pantun tidak lengkap');
      }
      return Pantun.fromJson(data);
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  Future<Pantun> createReply({
    required String parentId,
    required List<String> lines,

    /// Null = server deteksi sendiri (ABAB lalu AAAA).
    String? rhymeScheme,
    String? categoryId,
    String? language,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$parentId/replies',
      data: {
        'lines': lines,
        'rhyme_scheme': ?rhymeScheme,
        'category_id': ?categoryId,
        'language': ?language,
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw const PantunFailure('Data balasan tidak lengkap');
    }
    return Pantun.fromJson(data);
  }

  /// Balas pantun teks + bacaan suara (multipart; durasi 10-60s).
  Future<Pantun> createReplyWithAudio({
    required String parentId,
    required List<String> lines,
    required File audioFile,
    required int durationMs,
    String? rhymeScheme,
    String? categoryId,
    String? language,
  }) async {
    try {
      final form = await _audioForm(
        lines: lines,
        audioFile: audioFile,
        durationMs: durationMs,
        rhymeScheme: rhymeScheme,
        categoryId: categoryId,
        language: language,
      );
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/$parentId/replies/audio',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const PantunFailure('Data balasan tidak lengkap');
      }
      return Pantun.fromJson(data);
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  Future<FormData> _audioForm({
    required List<String> lines,
    required File audioFile,
    required int durationMs,
    String? rhymeScheme,
    String? categoryId,
    String? language,
  }) async {
    final name = audioFile.path.split(Platform.pathSeparator).last;
    final lower = name.toLowerCase();
    final (contentType, filename) = lower.endsWith('.wav')
        ? (DioMediaType('audio', 'wav'), 'recording.wav')
        : lower.endsWith('.webm')
        ? (DioMediaType('audio', 'webm'), 'recording.webm')
        : lower.endsWith('.ogg')
        ? (DioMediaType('audio', 'ogg'), 'recording.ogg')
        : lower.endsWith('.mp3')
        ? (DioMediaType('audio', 'mpeg'), 'recording.mp3')
        : (DioMediaType('audio', 'mp4'), 'recording.m4a');

    // Voice-only: kirim [] supaya server tidak memaksa rima.
    return FormData.fromMap({
      'lines': jsonEncode(lines),
      'duration_ms': durationMs.toString(),
      'rhyme_scheme': ?rhymeScheme,
      'category_id': ?categoryId,
      'language': ?language,
      'audio': await MultipartFile.fromFile(
        audioFile.path,
        filename: filename,
        contentType: contentType,
      ),
    });
  }

  Future<Pantun> updateReply({
    required String replyId,
    required List<String> lines,
    String? rhymeScheme,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '$_base/replies/$replyId',
        data: {
          'lines': lines,
          'rhyme_scheme': ?rhymeScheme,
        },
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw PantunFailure(l10n.pantunReplyEditIncomplete);
      }
      return Pantun.fromJson(data);
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  Future<PantunReplyEditHistoryWire> replyEditHistory(String replyId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/replies/$replyId/edit-history',
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw PantunFailure(l10n.pantunReplyEditHistoryIncomplete);
      }
      return PantunReplyEditHistoryWire.fromJson(data);
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  Future<void> deleteReply(String replyId) async {
    try {
      await _dio.delete('$_base/replies/$replyId');
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  /// Hapus pantun milik sendiri (soft delete di server).
  Future<void> deletePantun(String id) async {
    try {
      await _dio.delete('$_base/$id');
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  String _reactionPath({required String id, String? parentPantunId}) {
    if (parentPantunId == null) return '$_base/$id/reactions';
    return '$_base/$parentPantunId/replies/$id/reactions';
  }

  Future<JinyeReactionSummary> setReaction({
    required String id,
    required String kind,
    String? parentPantunId,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        _reactionPath(id: id, parentPantunId: parentPantunId),
        data: {'kind': kind},
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const PantunFailure('Data reaksi tidak lengkap');
      }
      return JinyeReactionSummary.fromJson(data);
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  Future<JinyeReactionSummary> clearReaction({
    required String id,
    String? parentPantunId,
  }) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(
        _reactionPath(id: id, parentPantunId: parentPantunId),
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const PantunFailure('Data reaksi tidak lengkap');
      }
      return JinyeReactionSummary.fromJson(data);
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }

  /// Laporkan pantun/balasan untuk ditinjau admin. Konten tetap tayang.
  /// [targetType] `pantun` | `pantun_reply`.
  Future<void> report({
    required String targetType,
    required String targetId,
    required String reasonCode,
    String? note,
  }) async {
    try {
      await _dio.post(
        '$_base/reports',
        data: {
          'target_type': targetType,
          'target_id': targetId,
          'reason_code': reasonCode,
          'note': ?note,
        },
      );
    } on DioException catch (e) {
      throw PantunFailure(_messageFrom(e));
    }
  }
}

PantunPage _pageFromJson(Map<String, dynamic>? envelope) {
  final data = envelope?['data'];
  final meta = envelope?['meta'];
  if (data is! List) {
    throw const PantunFailure('Data feed pantun tidak lengkap');
  }
  return PantunPage(
    data
        .map((e) => Pantun.fromJson(e as Map<String, dynamic>))
        .toList(growable: false),
    meta is Map ? meta['next_cursor'] as String? : null,
    meta is Map ? (meta['has_more'] as bool? ?? false) : false,
  );
}

/// Pesan error dari envelope API (`message`) atau fallback status.
String _messageFrom(DioException e) {
  final data = e.response?.data;
  if (data is Map<String, dynamic>) {
    final message = data['message'];
    if (message is String && message.isNotEmpty) return message;
  }
  final status = e.response?.statusCode;
  if (status == 401) return 'Sesi berakhir, silakan masuk kembali';
  if (status == 429) return l10n.pantunRateLimited;
  if (status != null && status >= 500) {
    return l10n.pantunServerError;
  }
  return l10n.pantunRequestFailed;
}

final pantunApiProvider = Provider<PantunApi>(
  (ref) => PantunApi(ref.watch(dioProvider)),
);

class PantunReplyEditHistoryWire {
  PantunReplyEditHistoryWire({
    required this.currentLines,
    required this.currentRhymeScheme,
    required this.revisions,
  });

  final List<String> currentLines;
  final String currentRhymeScheme;
  final List<PantunReplyEditRevisionWire> revisions;

  factory PantunReplyEditHistoryWire.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final revisionsRaw = json['revisions'];
    final revisions = <PantunReplyEditRevisionWire>[];
    if (revisionsRaw is List) {
      for (final raw in revisionsRaw) {
        if (raw is! Map<String, dynamic>) continue;
        final linesRaw = raw['lines'];
        if (linesRaw is! List) continue;
        revisions.add(
          PantunReplyEditRevisionWire(
            lines: linesRaw.map((e) => e.toString()).toList(growable: false),
            rhymeScheme: raw['rhyme_scheme']?.toString() ?? 'ABAB',
            createdAt: raw['created_at']?.toString() ?? '',
          ),
        );
      }
    }
    if (current is Map<String, dynamic>) {
      final linesRaw = current['lines'];
      return PantunReplyEditHistoryWire(
        currentLines: linesRaw is List
            ? linesRaw.map((e) => e.toString()).toList(growable: false)
            : const [],
        currentRhymeScheme: current['rhyme_scheme']?.toString() ?? 'ABAB',
        revisions: revisions,
      );
    }
    return PantunReplyEditHistoryWire(
      currentLines: const [],
      currentRhymeScheme: 'ABAB',
      revisions: revisions,
    );
  }
}

class PantunReplyEditRevisionWire {
  PantunReplyEditRevisionWire({
    required this.lines,
    required this.rhymeScheme,
    required this.createdAt,
  });

  final List<String> lines;
  final String rhymeScheme;
  final String createdAt;
}
