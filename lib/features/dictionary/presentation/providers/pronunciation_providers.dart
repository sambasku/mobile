import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/pronunciation_audio_upload_service.dart';
import '../../data/written_pronunciation_service.dart';

part 'pronunciation_providers.g.dart';

@riverpod
PronunciationAudioUploadService pronunciationAudioUploadService(Ref ref) {
  return PronunciationAudioUploadService(ref.watch(dioProvider));
}

final writtenPronunciationServiceProvider =
    Provider<WrittenPronunciationService>((ref) {
      return WrittenPronunciationService(ref.watch(dioProvider));
    });

/// Set true setelah 503 - sembunyikan tombol rekam di halaman ini.
@riverpod
class PronunciationUploadUnavailable extends _$PronunciationUploadUnavailable {
  @override
  bool build(String wordId) => false;

  void markUnavailable() {
    state = true;
  }
}

/// Toast 503 sekali per sesi halaman.
@riverpod
class PronunciationUploadToastShown extends _$PronunciationUploadToastShown {
  @override
  bool build(String wordId) => false;

  bool markShown() {
    if (state) return false;
    state = true;
    return true;
  }
}
