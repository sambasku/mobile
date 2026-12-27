import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_person_tile.dart';

/// Sheet pilih orang: [ListView.separated] + [BejelujorPersonListRow].
Future<BejelujorPerson?> showBejelujorPersonPickSheet(
  BuildContext context, {
  required AppLocalizations l10n,
  required BejelujorGraphSnapshot graph,
  required List<BejelujorPerson> candidates,
  required String title,
}) {
  return showModalBottomSheet<BejelujorPerson>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BejelujorPersonPickSheetBody(
      l10n: l10n,
      graph: graph,
      candidates: candidates,
      title: title,
    ),
  );
}

class _BejelujorPersonPickSheetBody extends StatefulWidget {
  const _BejelujorPersonPickSheetBody({
    required this.l10n,
    required this.graph,
    required this.candidates,
    required this.title,
  });

  final AppLocalizations l10n;
  final BejelujorGraphSnapshot graph;
  final List<BejelujorPerson> candidates;
  final String title;

  @override
  State<_BejelujorPersonPickSheetBody> createState() =>
      _BejelujorPersonPickSheetBodyState();
}

class _BejelujorPersonPickSheetBodyState
    extends State<_BejelujorPersonPickSheetBody> {
  final _query = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  double _sheetHeight(BuildContext context) {
    final media = MediaQuery.of(context);
    final available = media.size.height - media.viewInsets.bottom;
    if (available <= 0) return 0;
    final target = available * 0.78;
    final minH = available < 320 ? available : 300.0;
    return target.clamp(minH, available);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final q = _query.text.trim().toLowerCase();
    final unknown = widget.l10n.bejelujorPersonUnknown;
    final filtered = [
      for (final person in widget.candidates)
        if (q.isEmpty || person.displayLabel(unknown).toLowerCase().contains(q))
          person,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _sheetHeight(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                child: Row(
                  children: [
                    Icon(
                      FLucideIcons.users,
                      size: 18,
                      color: theme.colors.primary,
                    ),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.lg.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    FButton(
                      variant: FButtonVariant.ghost,
                      onPress: () => Navigator.of(context).pop(),
                      child: const Icon(FLucideIcons.x, size: 18),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FTextField(
                  control: FTextFieldControl.managed(
                    controller: _query,
                    onChange: (_) => setState(() {}),
                  ),
                  hint: widget.l10n.bejelujorSearchPersonHint,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                ),
              ),
              const Gap(8),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            widget.l10n.bejelujorSearchPersonEmpty,
                            textAlign: TextAlign.center,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: _scroll,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final person = filtered[index];
                          return BejelujorPersonListRow(
                            graph: widget.graph,
                            person: person,
                            onTap: () => Navigator.pop(context, person),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
