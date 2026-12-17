import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../vote/presentation/providers/vote_deck_providers.dart';

/// Muat ulang deck nilai kata (tab Kontribusi): tombol refresh header
/// portrait, pull-to-refresh, dan action sidebar landscape.
Future<void> refreshVoteDeck(WidgetRef ref) async {
  await Future.wait([
    ref.read(voteDeckControllerProvider.notifier).refresh(),
    ref.refresh(voteDeckGuestSamplesProvider.future),
  ]);
}
