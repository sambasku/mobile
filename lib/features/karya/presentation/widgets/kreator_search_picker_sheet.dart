import 'dart:async';

import 'package:dio/dio.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/compact_search_hit_tile.dart';
import '../../domain/karya.dart';
import '../karya_providers.dart';

/// Hasil pilih kreator dari bottom sheet (#418).
sealed class KreatorPick {
  const KreatorPick();
}

/// Kreator yang sudah ada di katalog.
final class KreatorPickExisting extends KreatorPick {
  const KreatorPickExisting({
    required this.id,
    required this.displayName,
    this.slug,
  });

  final String id;
  final String displayName;
  final String? slug;
}

/// Nama baru - submit tanpa [kreatorId]; server `findOrCreate`.
final class KreatorPickNewName extends KreatorPick {
  const KreatorPickNewName(this.displayName);

  final String displayName;
}

/// Bottom sheet cari / pilih kreator (usul lagu & film).
///
/// Buka sheet = list default langsung (`GET /kreators` tanpa `q`).
/// Return [KreatorPick], atau null jika batal.
Future<KreatorPick?> showKreatorSearchPickerSheet(
  BuildContext context, {
  String? title,
  String? initialQuery,
}) {
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<KreatorPick>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => UncontrolledProviderScope(
      container: container,
      child: _KreatorSearchPickerSheetBody(
        title: title,
        initialQuery: initialQuery,
      ),
    ),
  );
}

class _KreatorSearchPickerSheetBody extends ConsumerStatefulWidget {
  const _KreatorSearchPickerSheetBody({
    this.title,
    this.initialQuery,
  });

  final String? title;
  final String? initialQuery;

  @override
  ConsumerState<_KreatorSearchPickerSheetBody> createState() =>
      _KreatorSearchPickerSheetBodyState();
}

class _KreatorSearchPickerSheetBodyState
    extends ConsumerState<_KreatorSearchPickerSheetBody> {
  late final TextEditingController _queryCtrl;
  Timer? _debounce;
  int _seq = 0;
  bool _loading = false;
  bool _loaded = false;
  bool _error = false;
  List<KreatorSuggest> _hits = const [];

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.initialQuery ?? '');
    _queryCtrl.addListener(_onQueryChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_search());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _queryCtrl.removeListener(_onQueryChanged);
    _queryCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      unawaited(_search());
    });
  }

  double _sheetHeight(BuildContext context) {
    final media = MediaQuery.of(context);
    final available = media.size.height - media.viewInsets.bottom;
    if (available <= 0) return 0;
    final target = available * 0.75;
    final minH = available < 320 ? available : 280.0;
    return target.clamp(minH, available);
  }

  Future<void> _search() async {
    final q = _queryCtrl.text.trim();
    final seq = ++_seq;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final items = await ref.read(karyaApiProvider).searchKreators(q);
      if (!mounted || seq != _seq) return;
      setState(() {
        _hits = items;
        _loaded = true;
        _loading = false;
        _error = false;
      });
    } on DioException {
      if (!mounted || seq != _seq) return;
      setState(() {
        _hits = const [];
        _loaded = true;
        _loading = false;
        _error = true;
      });
    } on Object {
      if (!mounted || seq != _seq) return;
      setState(() {
        _hits = const [];
        _loaded = true;
        _loading = false;
        _error = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final q = _queryCtrl.text.trim();
    final exactHit = _hits.any(
      (h) => h.displayName.toLowerCase() == q.toLowerCase(),
    );
    final canUseNew = q.length >= 2 && !exactHit && !_loading && !_error;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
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
                    FLucideIcons.search,
                    size: 18,
                    color: theme.colors.primary,
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      widget.title ?? l10n.karyaKreatorSheetTitle,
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
                l10n.karyaKreatorSheetIntro,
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
                hint: l10n.karyaKreatorSheetHint,
                textInputAction: TextInputAction.search,
                onSubmit: (_) {
                  _debounce?.cancel();
                  unawaited(_search());
                },
                suffixBuilder: _loading
                    ? (context, style, _) => Padding(
                          padding: style.clearButtonPadding,
                          child: const FCircularProgress(size: .sm),
                        )
                    : null,
              ),
            ),
            if (_loaded && !_loading && !_error && _hits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Text(
                  l10n.karyaKreatorSheetCount(_hits.length),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
              ),
            const Gap(8),
            Expanded(
              child: !_loaded && _loading
                  ? const Center(child: FCircularProgress(size: .sm))
                  : _error
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              l10n.karyaKreatorSheetError,
                              textAlign: TextAlign.center,
                              style: theme.typography.body.sm.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                          ),
                        )
                      : _hits.isEmpty && !canUseNew && !_loading
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Text(
                                  l10n.karyaKreatorSheetEmpty,
                                  textAlign: TextAlign.center,
                                  style: theme.typography.body.sm.copyWith(
                                    color: theme.colors.mutedForeground,
                                  ),
                                ),
                              ),
                            )
                          : ListView.builder(
                              itemCount: _hits.length + (canUseNew ? 1 : 0),
                              padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              itemBuilder: (context, index) {
                                if (index < _hits.length) {
                                  final hit = _hits[index];
                                  return CompactSearchHitTile(
                                    title: hit.displayName,
                                    titleBold: true,
                                    onTap: () => Navigator.of(context).pop(
                                      KreatorPickExisting(
                                        id: hit.id,
                                        displayName: hit.displayName,
                                        slug: hit.slug,
                                      ),
                                    ),
                                  );
                                }
                                return Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    8,
                                    8,
                                    0,
                                  ),
                                  child: FButton(
                                    variant: FButtonVariant.outline,
                                    onPress: () => Navigator.of(context).pop(
                                      KreatorPickNewName(q),
                                    ),
                                    child: Text(
                                      l10n.karyaKreatorSheetUseNew(q),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
