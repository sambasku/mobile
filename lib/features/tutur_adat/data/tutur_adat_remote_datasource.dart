import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../../core/models/api_response.dart';
import '../domain/tutur_adat.entity.dart';

part 'tutur_adat_remote_datasource.g.dart';

@RestApi()
abstract interface class TuturAdatRemoteDatasource {
  factory TuturAdatRemoteDatasource(
    Dio dio, {
    String? baseUrl,
    ParseErrorLogger? errorLogger,
  }) = _TuturAdatRemoteDatasource;

  @GET('/api/v1/tutur-adat/entries')
  Future<ApiResponse<TuturAdatEntryPage>> listEntries(
    @Queries() Map<String, dynamic> query,
  );

  @GET('/api/v1/tutur-adat/entries/search')
  Future<ApiResponse<TuturAdatEntryPage>> searchEntries(
    @Queries() Map<String, dynamic> query,
  );

  @GET('/api/v1/tutur-adat/entries/{slug}')
  Future<ApiResponse<TuturAdatEntry>> getEntry(@Path('slug') String slug);

  @GET('/api/v1/tutur-adat/categories')
  Future<ApiResponse<TuturAdatCategoryList>> getCategories();

  @GET('/api/v1/tutur-adat/tags')
  Future<ApiResponse<TuturAdatTagList>> getTags(
    @Queries() Map<String, dynamic> query,
  );

  /// Response bisa contribution wire ATAU `{published:true, entry:...}` (verifikator).
  @POST('/api/v1/tutur-adat/contributions')
  Future<HttpResponse<dynamic>> submitContributionRaw(
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/v1/tutur-adat/contributions/{id}')
  Future<ApiResponse<TuturAdatMyContributionItem>> updateContribution(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/v1/tutur-adat/me/contributions')
  Future<ApiResponse<TuturAdatMyContributionPage>> getMyContributions(
    @Queries() Map<String, dynamic> query,
  );

  @POST('/api/v1/tutur-adat/reports')
  Future<ApiResponse<void>> submitReport(@Body() Map<String, dynamic> body);

  /// Set clap user (login) - PUT /api/v1/tutur-adat/entries/:id/claps.
  @PUT('/api/v1/tutur-adat/entries/{id}/claps')
  Future<ApiResponse<TuturAdatClapResult>> setClapCount(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
