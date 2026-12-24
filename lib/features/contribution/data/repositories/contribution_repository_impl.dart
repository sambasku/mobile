import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/models/api_response.dart';
import '../../../dictionary/presentation/utils/pronunciation_format.dart';
import '../../domain/entities/submit_word_result.dart';
import '../../domain/failures/contribution_failure.dart';
import '../../domain/repositories/contribution_repository.dart';
import '../datasources/contribution_remote_datasource.dart';
import '../models/create_word_example_dto.dart';
import '../models/create_word_image_dto.dart';
import '../models/create_word_meaning_dto.dart';
import '../models/create_word_pronunciation_dto.dart';
import '../models/create_word_related_word_dto.dart';
import '../models/create_word_request_dto.dart';
import '../models/create_word_translation_dto.dart';
import '../models/create_word_variant_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

class ContributionRepositoryImpl implements ContributionRepository {
  ContributionRepositoryImpl(this._remoteDatasource);

  final ContributionRemoteDatasource _remoteDatasource;

  @override
  Future<Either<ContributionFailure, SubmitWordResult>> submitAnon({
    required String lemma,
    required String languageId,
    required List<SubmitWordMeaning> meanings,
    String? dialectId,
    String wordType = 'word',
    List<String> categoryIds = const [],
    List<String> usageLabels = const [],
    String? notes,
    List<String> spellingVariants = const [],
    List<SubmitWordRelation> relatedWords = const [],
    required String translationLanguageId,
    List<SubmitWordImage> images = const [],
    String? pronunciationValue,
    String? searchMissId,
  }) async {
    try {
      final imageDtos = images
          .map(
            (img) => CreateWordImageDto(
              url: img.url,
              providerFileId: img.providerFileId,
              provider: img.provider,
              sha: img.sha,
              altText: img.altText,
              isPrimary: img.isPrimary,
              contentWarnings: List<String>.from(img.contentWarnings),
              attribution: img.attribution?.toJson(),
            ),
          )
          .toList(growable: false);

      final variantDtos = spellingVariants
          .map((form) => CreateWordVariantDto(form: form))
          .toList(growable: false);
      final relatedDtos = relatedWords
          .map(
            (r) => CreateWordRelatedWordDto(
              relationType: r.relationType,
              lemma: r.lemma,
            ),
          )
          .toList(growable: false);

      final meaningDtos = <CreateWordMeaningDto>[];
      for (var i = 0; i < meanings.length; i++) {
        final m = meanings[i];
        meaningDtos.add(
          CreateWordMeaningDto(
            wordClassId: m.wordClassId,
            definition: m.definition,
            isHaveDefinition: m.isHaveDefinition,
            isHaveTranslation: m.isHaveTranslation,
            meaningSource: m.meaningSource,
            orderIndex: i + 1,
            translations: m.translationTexts
                .map(
                  (text) => CreateWordTranslationDto(
                    languageId: translationLanguageId,
                    translationText: text,
                  ),
                )
                .toList(growable: false),
            examples: m.exampleSentences.isEmpty
                ? null
                : m.exampleSentences
                      .map(
                        (sentence) => CreateWordExampleDto(
                          sourceLanguageId: languageId,
                          sourceSentence: sentence,
                        ),
                      )
                      .toList(growable: false),
          ),
        );
      }

      final ipa = pronunciationRaw(pronunciationValue);
      final body = CreateWordRequestDto(
        lemma: lemma,
        languageId: languageId,
        dialectId: dialectId,
        wordType: wordType,
        meanings: meaningDtos,
        categoryIds: categoryIds,
        usageLabels: usageLabels,
        notes: notes,
        variants: variantDtos.isEmpty ? null : variantDtos,
        relatedWords: relatedDtos.isEmpty ? null : relatedDtos,
        images: imageDtos.isEmpty ? null : imageDtos,
        pronunciation: ipa.isEmpty
            ? null
            : CreateWordPronunciationDto(value: ipa),
        searchMissId: searchMissId,
      );

      final response = await _remoteDatasource.submitWord(body);

      if (response.success == false) {
        return Either.left(
          ContributionFailure(
            response.message ?? l10n.contributeSubmitFailed,
            errorCode: response.errorCode,
            details: response.details ?? const <ApiErrorDetail>[],
          ),
        );
      }

      final data = response.data;
      if (data == null) {
        return Either.left(
          ContributionFailure(
            response.message ?? l10n.contributeSubmitFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final wordId = data.wordId;
      final status = data.status;

      if (wordId.isEmpty) {
        return Either.left(
          ContributionFailure(
            l10n.contributeSubmitNoWordId,
            errorCode: 'INTERNAL_ERROR',
          ),
        );
      }

      return Either.right(
        SubmitWordResult(
          wordId: wordId,
          status: status,
          message: response.message,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        ContributionFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  @override
  Future<Either<ContributionFailure, String>> confirmDuplicateMeaning({
    required String wordId,
    required String meaningId,
    required int value,
  }) async {
    try {
      final response = await _remoteDatasource.confirmDuplicateMeaning({
        'word_id': wordId,
        'meaning_id': meaningId,
        'value': value,
      });
      if (response.success == false) {
        return Either.left(
          ContributionFailure(
            response.message ?? l10n.contributeConfirmFailed,
            errorCode: response.errorCode,
            details: response.details ?? const <ApiErrorDetail>[],
          ),
        );
      }
      final data = response.data;
      return Either.right(
        data?.message ?? l10n.contributeConfirmThanks,
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        ContributionFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  ContributionFailure _mapDio(DioException error) {
    final data = error.response?.data;
    final rawDetails = data is Map ? data['details'] : null;
    final payload = data is Map ? data['data'] : null;
    return ContributionFailure(
      error.errorText(
        error.response?.statusCode == 400
            ? l10n.contributeValidationFailed
            : error.statusText(rateLimited: l10n.contributeRateLimited) ??
                  l10n.contributeGenericFailed,
      ),
      errorCode: error.apiCode,
      details: rawDetails is List
          ? rawDetails
                .whereType<Map<String, dynamic>>()
                .map(ApiErrorDetail.fromJson)
                .toList(growable: false)
          : const <ApiErrorDetail>[],
      data: payload is Map<String, dynamic> ? payload : null,
    );
  }
}
