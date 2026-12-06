import '../../../core/models/api_response.dart';
import '../data/tutur_adat_remote_datasource.dart';
import 'tutur_adat.entity.dart';

abstract interface class TuturAdatRepository {
  Future<ApiResponse<TuturAdatEntryPage>> listEntries(
    Map<String, dynamic> query,
  );
  Future<ApiResponse<TuturAdatEntryPage>> searchEntries(
    Map<String, dynamic> query,
  );
  Future<ApiResponse<TuturAdatEntry>> getEntry(String slug);
  Future<ApiResponse<TuturAdatCategoryList>> getCategories();
  Future<ApiResponse<TuturAdatTagList>> getTags(Map<String, dynamic> query);
  /// Sukses saja - bentuk data verifikator vs usulan biasa berbeda.
  Future<void> submitContribution(SubmitTuturAdatContributionPayload body);
  Future<ApiResponse<TuturAdatMyContributionItem>> updateContribution(
    String id,
    Map<String, dynamic> body,
  );
  Future<ApiResponse<TuturAdatMyContributionPage>> getMyContributions(
    Map<String, dynamic> query,
  );
  Future<void> submitReport({
    required String targetType,
    required String targetId,
    required String reasonCode,
    String? note,
  });
  Future<ApiResponse<TuturAdatClapResult>> setClapCount(String id, int count);
}

class TuturAdatRepositoryImpl implements TuturAdatRepository {
  TuturAdatRepositoryImpl(this._remote);
  final TuturAdatRemoteDatasource _remote;

  @override
  Future<ApiResponse<TuturAdatEntryPage>> listEntries(
    Map<String, dynamic> query,
  ) => _remote.listEntries(query);

  @override
  Future<ApiResponse<TuturAdatEntryPage>> searchEntries(
    Map<String, dynamic> query,
  ) => _remote.searchEntries(query);

  @override
  Future<ApiResponse<TuturAdatEntry>> getEntry(String slug) =>
      _remote.getEntry(slug);

  @override
  Future<ApiResponse<TuturAdatCategoryList>> getCategories() =>
      _remote.getCategories();

  @override
  Future<ApiResponse<TuturAdatTagList>> getTags(Map<String, dynamic> query) =>
      _remote.getTags(query);

  @override
  Future<void> submitContribution(
    SubmitTuturAdatContributionPayload body,
  ) async {
    final res = await _remote.submitContributionRaw(body.toJson());
    final status = res.response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw StateError('tutur adat submit failed: $status');
    }
  }

  @override
  Future<ApiResponse<TuturAdatMyContributionItem>> updateContribution(
    String id,
    Map<String, dynamic> body,
  ) => _remote.updateContribution(id, body);

  @override
  Future<ApiResponse<TuturAdatMyContributionPage>> getMyContributions(
    Map<String, dynamic> query,
  ) => _remote.getMyContributions(query);

  @override
  Future<void> submitReport({
    required String targetType,
    required String targetId,
    required String reasonCode,
    String? note,
  }) => _remote.submitReport({
    'target_type': targetType,
    'target_id': targetId,
    'reason_code': reasonCode,
    if (note != null && note.isNotEmpty) 'note': note,
  });

  @override
  Future<ApiResponse<TuturAdatClapResult>> setClapCount(String id, int count) =>
      _remote.setClapCount(id, {'count': count});
}
