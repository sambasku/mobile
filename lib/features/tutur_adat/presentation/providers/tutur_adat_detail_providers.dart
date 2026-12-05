import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tutur_adat_providers.dart';
import '../../domain/tutur_adat.entity.dart';

final tuturAdatEntryProvider = FutureProvider.autoDispose
    .family<TuturAdatEntry?, String>((ref, slug) async {
      final repo = ref.watch(tuturAdatRepositoryProvider);
      final resp = await repo.getEntry(slug);
      return resp.data;
    });
