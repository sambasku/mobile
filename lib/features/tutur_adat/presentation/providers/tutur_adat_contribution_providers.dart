import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tutur_adat_providers.dart';
import '../../domain/tutur_adat.entity.dart';

final myTuturAdatContributionsProvider =
    FutureProvider.autoDispose<List<TuturAdatMyContributionItem>>((ref) async {
      final repo = ref.watch(tuturAdatRepositoryProvider);
      final resp = await repo.getMyContributions({'limit': 50});
      return resp.data?.items ?? [];
    });
