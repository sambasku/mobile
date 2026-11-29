import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import 'petakate_api.dart';

final petakateApiProvider = Provider<PetakateApi>(
  (ref) => PetakateApi(ref.watch(dioProvider)),
);