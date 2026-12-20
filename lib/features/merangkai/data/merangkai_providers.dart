import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import 'merangkai_api.dart';

final merangkaiApiProvider = Provider<MerangkaiApi>(
  (ref) => MerangkaiApi(ref.watch(dioProvider)),
);