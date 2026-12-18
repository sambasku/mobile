import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bekesah_providers.dart';
import '../../domain/bekesah_models.dart';

final bekesahDetailProvider = FutureProvider.autoDispose
    .family<BekesahCard, String>((ref, id) async {
      final result = await ref.watch(bekesahRepositoryProvider).getDetail(id);
      return result.match((failure) => throw failure, (card) => card);
    });
