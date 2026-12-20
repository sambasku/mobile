import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../providers/vote_deck_providers.dart';

/// Muat ulang deck nilai kata (tab Kontribusi): tombol refresh di action
/// bar (kanan Perbaiki), pull-to-refresh, dan guest samples.
Future<void> refreshVoteDeck(WidgetRef ref) async {
  await Future.wait([
    ref.read(voteDeckControllerProvider.notifier).refresh(),
    ref.refresh(voteDeckGuestSamplesProvider.future),
  ]);
}
