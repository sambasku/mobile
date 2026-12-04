import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/bejelujor_nominatim.dart';
import '../../data/bejelujor_providers.dart';

/// Nilai tempat di form event: teks bebas dan/atau id `places` ter-geocode.
class BejelujorPlaceValue {
  const BejelujorPlaceValue({this.text = '', this.placeId});

  final String text;
  final String? placeId;

  bool get isGeocoded => placeId != null && placeId!.trim().isNotEmpty;
}

/// Field tempat event: ketik manual atau cari Nominatim (bias Indonesia).
class BejelujorPlaceField extends HookConsumerWidget {
  const BejelujorPlaceField({
    super.key,
    required this.treeId,
    required this.initial,
    required this.enabled,
    required this.hint,
    required this.onChanged,
  });

  final String treeId;
  final BejelujorPlaceValue initial;
  final bool enabled;
  final String hint;
  final ValueChanged<BejelujorPlaceValue> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final ctrl = useTextEditingController(text: initial.text);
    final placeId = useState<String?>(initial.placeId);
    final geocodedLabel = useState<String?>(null);

    useEffect(() {
      if (initial.placeId == null) return null;
      var cancelled = false;
      () async {
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        final place = await repo.getPlace(initial.placeId!);
        if (cancelled || !context.mounted || place == null) return;
        geocodedLabel.value = place.shortLabel;
      }();
      return () => cancelled = true;
    }, [initial.placeId]);

    void emit({String? text, String? id}) {
      onChanged(
        BejelujorPlaceValue(
          text: text ?? ctrl.text,
          placeId: id,
        ),
      );
    }

    Future<void> openSearch() async {
      if (!enabled) return;
      final picked = await showModalBottomSheet<BejelujorNominatimHit>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (_) => _BejelujorPlaceSearchSheet(
          initialQuery: ctrl.text,
        ),
      );
      if (!context.mounted || picked == null) return;
      try {
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        final place = await repo.upsertPlaceFromHit(
          treeId: treeId,
          hit: picked,
        );
        if (!context.mounted) return;
        ctrl.text = place.shortLabel;
        placeId.value = place.id;
        geocodedLabel.value = place.shortLabel;
        emit(text: place.shortLabel, id: place.id);
      } catch (_) {
        if (!context.mounted) return;
        showFToast(
          context: context,
          title: Text(l10n.bejelujorPlaceSaveFailed),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: FTextField(
                enabled: enabled,
                control: FTextFieldControl.managed(
                  controller: ctrl,
                  onChange: (value) {
                    // Ketik manual = lepaskan geocode.
                    if (placeId.value != null) {
                      placeId.value = null;
                      geocodedLabel.value = null;
                    }
                    emit(text: value.text, id: null);
                  },
                ),
                hint: hint,
              ),
            ),
            const Gap(8),
            Semantics(
              button: true,
              label: l10n.bejelujorPlaceSearchAction,
              child: FButton(
                variant: FButtonVariant.outline,
                onPress: enabled ? openSearch : null,
                child: Icon(
                  FLucideIcons.mapPin,
                  size: 18,
                  color: theme.colors.primary,
                ),
              ),
            ),
          ],
        ),
        if (placeId.value != null) ...[
          const Gap(4),
          Row(
            children: [
              Icon(
                FLucideIcons.mapPinned,
                size: 14,
                color: theme.colors.mutedForeground,
              ),
              const Gap(4),
              Expanded(
                child: Text(
                  geocodedLabel.value ?? l10n.bejelujorPlaceGeocoded,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Semantics(
                button: true,
                label: l10n.bejelujorPlaceClearGeocode,
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          placeId.value = null;
                          geocodedLabel.value = null;
                          emit(id: null);
                        }
                      : null,
                  child: Icon(
                    FLucideIcons.x,
                    size: 14,
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BejelujorPlaceSearchSheet extends HookWidget {
  const _BejelujorPlaceSearchSheet({required this.initialQuery});

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final queryCtrl = useTextEditingController(text: initialQuery);
    final hits = useState<List<BejelujorNominatimHit>>(const []);
    final busy = useState(false);
    final error = useState(false);
    final nominatim = useMemoized(BejelujorNominatim.new);
    final debounce = useRef<Timer?>(null);

    useEffect(() {
      return () {
        debounce.value?.cancel();
        nominatim.dispose();
      };
    }, const []);

    Future<void> runSearch(String raw) async {
      final cleaned = raw.trim();
      if (cleaned.length < 3) {
        hits.value = const [];
        error.value = false;
        return;
      }
      busy.value = true;
      error.value = false;
      try {
        final result = await nominatim.search(cleaned);
        if (!context.mounted) return;
        hits.value = result;
      } on BejelujorNominatimException {
        if (!context.mounted) return;
        hits.value = const [];
        error.value = true;
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    useEffect(() {
      final q = initialQuery.trim();
      if (q.length >= 3) {
        runSearch(q);
      }
      return null;
    }, const []);

    final bottom = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom + keyboard),
      child: SizedBox(
        height: maxHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bejelujorPlaceSearchTitle,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(8),
            FTextField(
              control: FTextFieldControl.managed(
                controller: queryCtrl,
                onChange: (value) {
                  debounce.value?.cancel();
                  debounce.value = Timer(
                    const Duration(milliseconds: 450),
                    () => runSearch(value.text),
                  );
                },
              ),
              hint: l10n.bejelujorPlaceSearchHint,
            ),
            const Gap(8),
            if (busy.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: FCircularProgress(size: .sm)),
              )
            else if (error.value)
              Text(
                l10n.bejelujorPlaceSearchFailed,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.destructive,
                ),
              )
            else
              Expanded(
                child: hits.value.isEmpty
                    ? Text(
                        l10n.bejelujorPlaceSearchEmpty,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      )
                    : ListView.builder(
                        itemCount: hits.value.length,
                        itemBuilder: (context, index) {
                          final hit = hits.value[index];
                          final subtitle = [
                            if (hit.admin2 != null) hit.admin2,
                            if (hit.admin1 != null) hit.admin1,
                            if (hit.countryCode != null)
                              hit.countryCode!.toUpperCase(),
                          ].whereType<String>().join(' · ');
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: FTile(
                              title: Text(hit.shortLabel),
                              subtitle: Text(
                                subtitle.isEmpty ? hit.displayName : subtitle,
                              ),
                              onPress: () => Navigator.pop(context, hit),
                            ),
                          );
                        },
                      ),
              ),
            const Gap(8),
            Text(
              l10n.bejelujorPlaceOsmAttribution,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(8),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: () => Navigator.pop(context),
              child: Text(l10n.bejelujorCancel),
            ),
          ],
        ),
      ),
    );
  }
}
