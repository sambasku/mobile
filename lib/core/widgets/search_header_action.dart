import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/search_hub/search_hub_router.dart';
import '../../l10n/app_localizations.dart';
import 'header_action_icon.dart';

/// Buka hub pencarian (#518).
void openSearchHub(BuildContext context) {
  context.push(SearchHubRouter.hub.path);
}

/// Tombol cari di header beranda (kiri lonceng).
class SearchHeaderAction extends StatelessWidget {
  const SearchHeaderAction({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FHeaderAction(
      icon: const Icon(FLucideIcons.search, size: kHeaderActionIconSize),
      semanticsLabel: l10n.searchHeaderSemantics,
      onPress: () => openSearchHub(context),
    );
  }
}
