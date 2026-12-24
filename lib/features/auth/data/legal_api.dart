import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';

typedef LegalDocument = ({String? version, String? title, String? url});
typedef LegalDocuments = ({LegalDocument terms, LegalDocument privacy});
typedef LegalConsent = ({String documentType, String documentVersion});

/// Dokumen legal aktif dan persetujuan pengguna.
class LegalApi {
  const LegalApi(this._dio);

  final Dio _dio;

  /// Null bila server tidak mengirim data.
  Future<LegalDocuments?> current() async {
    final res = await _dio.get<Map<String, dynamic>>('/api/v1/legal/current');
    final data = res.data?['data'] as Map<String, dynamic>?;
    if (data == null) return null;
    return (
      terms: _document(data['terms']),
      privacy: _document(data['privacy']),
    );
  }

  Future<void> accept(List<LegalConsent> consents) =>
      _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/accept-legal',
        data: {
          'consents': [
            for (final c in consents)
              {
                'document_type': c.documentType,
                'document_version': c.documentVersion,
              },
          ],
          'client_id': 'sambasku-mobile',
          'source': 'social_gate',
        },
      );

  LegalDocument _document(Object? raw) {
    final map = raw as Map<String, dynamic>?;
    return (
      version: map?['version'] as String?,
      title: map?['title'] as String?,
      url: map?['url'] as String?,
    );
  }
}

final legalApiProvider = Provider<LegalApi>(
  (ref) => LegalApi(ref.watch(dioProvider)),
);
