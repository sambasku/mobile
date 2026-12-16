import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/compact_search_hit_tile.dart';
import '../../domain/karya.dart';
import '../karya_providers.dart';

/// Hasil pilih album dari bottom sheet (#496).
sealed class AlbumPick {
  const AlbumPick();
}

/// Album yang sudah dipakai lagu published kreator terkait.
final class AlbumPickExisting extends AlbumPick {
  const AlbumPickExisting(this.title);

  final String title;
}

/// Judul baru (teks bebas, bukan entitas).
final class AlbumPickNew extends AlbumPick {
  const AlbumPickNew(this.title);

  final String title;
}

/// Kosongkan album.
final class AlbumPickClear extends AlbumPick {
  const AlbumPickClear();
}

/// Bottom sheet pilih album. Saran = album lagu published milik semua
/// kreator tertaut ([kreatorSlugs], lewat `GET /kreators/:slug`). Tidak ada
/// saran = tetap bisa ketik judul baru. Return null jika batal.
Future<AlbumPick?> showAlbumPickerSheet(
  BuildContext context, {
  required List<String> kreatorSlugs,
  String? current,
}) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<AlbumPick>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => UncontrolledProviderScope(
      container: container,
      child: _AlbumPickerBody(kreatorSlugs: kreatorSlugs, current: current),
    ),
  );
}

class _AlbumRow {
  _AlbumRow(this.title);

  final String title;
  final Set<String> kreators = {};
}

class _AlbumPickerBody extends ConsumerStatefulWidget {
  const _AlbumPickerBody({required this.kreatorSlugs, this.current});

  final List<String> kreatorSlugs;
  final String? current;

  @override
  ConsumerState<_AlbumPickerBody> createState() => _AlbumPickerBodyState();
}

class _AlbumPickerBodyState extends ConsumerState<_AlbumPickerBody> {
  late final TextEditingController _queryCtrl;

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController()..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  double _sheetHeight(BuildContext context) {
    final media = MediaQuery.of(context);
    final available = media.size.height - media.viewInsets.bottom;
    if (available <= 0) return 0;
    final minH = available < 320 ? available : 280.0;
    return (available * 0.75).clamp(minH, available);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final q = _queryCtrl.text.trim();
    final qKey = albumKey(q);

    final profiles = [
      for (final slug in widget.kreatorSlugs)
        ref.watch(kreatorBySlugProvider(slug)),
    ];
    final loading = profiles.any((p) => p.isLoading);
    final allFailed =
        profiles.isNotEmpty && profiles.every((p) => p.hasError);

    final rows = <String, _AlbumRow>{};
    for (final p in profiles) {
      final profile = p.value;
      if (profile == null) continue;
      for (final title in distinctAlbumTitles(profile.karyas)) {
        rows
            .putIfAbsent(albumKey(title), () => _AlbumRow(title))
            .kreators
            .add(profile.displayName);
      }
    }
    final hits = rows.values
        .where((r) => qKey.isEmpty || albumKey(r.title).contains(qKey))
        .toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    final exact = rows.containsKey(qKey);
    final canUseNew = q.isNotEmpty && !exact;
    final hasCurrent = (widget.current ?? '').trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: _sheetHeight(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(
                children: [
                  Icon(
                    FLucideIcons.disc3,
                    size: 18,
                    color: theme.colors.primary,
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      l10n.karyaAlbumSheetTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.lg.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(FLucideIcons.x),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                l10n.karyaAlbumSheetIntro,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FTextField(
                control: FTextFieldControl.managed(controller: _queryCtrl),
                hint: l10n.karyaAlbumSheetHint,
                maxLength: 200,
                textInputAction: TextInputAction.done,
              ),
            ),
            const Gap(8),
            Expanded(
              child: loading && rows.isEmpty
                  ? const Center(child: FCircularProgress(size: .sm))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      children: [
                        if (hasCurrent && q.isEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: FButton(
                              variant: FButtonVariant.outline,
                              onPress: () => Navigator.of(
                                context,
                              ).pop(const AlbumPickClear()),
                              child: Text(l10n.karyaAlbumSheetClear),
                            ),
                          ),
                        for (final hit in hits)
                          CompactSearchHitTile(
                            title: hit.title,
                            titleBold: true,
                            subtitle: hit.kreators.join(', '),
                            onTap: () => Navigator.of(
                              context,
                            ).pop(AlbumPickExisting(hit.title)),
                          ),
                        if (hits.isEmpty && !canUseNew)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Text(
                              allFailed
                                  ? l10n.karyaAlbumSheetError
                                  : l10n.karyaAlbumSheetEmpty,
                              textAlign: TextAlign.center,
                              style: theme.typography.body.sm.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                          ),
                        if (canUseNew)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                            child: FButton(
                              variant: FButtonVariant.outline,
                              onPress: () => Navigator.of(
                                context,
                              ).pop(AlbumPickNew(q)),
                              child: Text(l10n.karyaAlbumSheetUseNew(q)),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
