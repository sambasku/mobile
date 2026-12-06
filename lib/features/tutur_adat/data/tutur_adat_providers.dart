import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../domain/tutur_adat_repository.dart';
import 'tutur_adat_remote_datasource.dart';

final tuturAdatRemoteDatasourceProvider = Provider<TuturAdatRemoteDatasource>(
  (ref) => TuturAdatRemoteDatasource(ref.watch(dioProvider)),
);

final tuturAdatRepositoryProvider = Provider<TuturAdatRepository>(
  (ref) => TuturAdatRepositoryImpl(ref.watch(tuturAdatRemoteDatasourceProvider)),
);
