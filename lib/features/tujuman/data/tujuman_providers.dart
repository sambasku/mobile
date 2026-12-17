import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../domain/tujuman_share_detail.dart';
import 'tujuman_api.dart';

final tujumanApiProvider = Provider<TujumanApi>(
  (ref) => TujumanApi(ref.watch(dioProvider)),
);
final tujumanShareDetailProvider =
    FutureProvider.autoDispose.family<TujumanShareDetail, String>(
  (ref, id) => ref.watch(tujumanApiProvider).fetchShare(id),
);
