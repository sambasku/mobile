import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import 'bekesah_repository.dart';

final bekesahRepositoryProvider = Provider<BekesahRepository>(
  (ref) => BekesahRepository(ref.watch(dioProvider)),
);
