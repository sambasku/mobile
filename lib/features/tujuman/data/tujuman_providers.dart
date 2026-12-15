import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import 'tujuman_api.dart';

final tujumanApiProvider = Provider<TujumanApi>(
  (ref) => TujumanApi(ref.watch(dioProvider)),
);