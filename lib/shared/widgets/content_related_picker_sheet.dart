import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../data/content_related_api.dart';
import '../models/content_related_link.dart';
import '../utils/content_related_nav.dart';
import 'option_picker_sheet.dart';

const _kContentRelatedMax = 12;

/// Pilih satu tautan terkait (kind lalu cari). Null = batal / penuh.
Future<ContentRelatedLink?> showContentRelatedPickerSheet(
  BuildContext context, {
  required List<ContentRelatedLink> selected,
}) async {
  final l10n = AppLocalizations.of(context);
  if (selected.length >= _kContentRelatedMax) {
    return null;
  }
  final kind = await showOptionPickerSheet<String>(
    context,
    title: l10n.contentRelatedPickKindTitle,
    subtitle: l10n.contentRelatedPickKindSubtitle,
    items: [
      OptionPickerItem(
        value: 'word',
        label: l10n.karyaRelatedKindWord,
      ),
      OptionPickerItem(
        value: 'article',
        label: l10n.karyaRelatedKindArticle,
      ),
      OptionPickerItem(
        value: 'place',
        label: l10n.karyaRelatedKindPlace,
      ),
      OptionPickerItem(
        value: 'event',
        label: l10n.karyaRelatedKindEvent,
      ),
      OptionPickerItem(
        value: 'usaha',
        label: l10n.karyaRelatedKindUsaha,
      ),
      OptionPickerItem(
        value: 'karya',
        label: l10n.karyaRelatedKindKarya,
      ),
      OptionPickerItem(
        value: 'kreator',
        label: l10n.karyaRelatedKindKreator,
      ),
      OptionPickerItem(
        value: 'cuisine',
        label: l10n.contentRelatedKindCuisine,
      ),
      OptionPickerItem(
        value: 'layanan',
        label: l10n.contentRelatedKindLayanan,
      ),
    ],
  );
  if (kind == null || !context.mounted) return null;

  final excludeIds = {for (final s in selected) s.id};
  final container = ProviderScope.containerOf(context);
  return showModalBottomSheet<ContentRelatedLink>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => UncontrolledProviderScope(
      container: container,
      child: _ContentRelatedSearchBody(
        kind: kind,
        excludeIds: excludeIds,
      ),
    ),
  );
}

class _ContentRelatedSearchBody extends ConsumerStatefulWidget {
  const _ContentRelatedSearchBody({
    required this.kind,
    required this.excludeIds,
  });

  final String kind;
  final Set<String> excludeIds;

  @override
  ConsumerState<_ContentRelatedSearchBody> createState() =>
      _ContentRelatedSearchBodyState();
}

class _ContentRelatedSearchBodyState
    extends ConsumerState<_ContentRelatedSearchBody> {
  final _queryCtrl = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;
  var _seq = 0;
  var _loading = false;
  var _loadingMore = false;
  var _searched = false;
  String? _nextCursor;
  List<ContentRelatedLink> _hits = const [];

  @override
  void initState() {
    super.initState();
    _queryCtrl.addListener(_onQueryChanged);
    _scroll.addListener(_onScroll);
    // Daftar default tanpa ketik; pagination wajib.
    WidgetsBinding.instance.addPostFrameCallback((_) => _search(reset: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _queryCtrl.removeListener(_onQueryChanged);
    _scroll.removeListener(_onScroll);
    _queryCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), () {
      _search(reset: true);
    });
  }

  void _onScroll() {
    if (!_scroll.hasClients || _loadingMore || _loading) return;
    if (_nextCursor == null || _nextCursor!.isEmpty) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 120) {
      _search(reset: false);
    }
  }

  Future<void> _search({required bool reset}) async {
    if (!reset && (_loadingMore || _nextCursor == null)) return;
    final q = _queryCtrl.text.trim();
    final seq = ++_seq;
    setState(() {
      if (reset) {
        _loading = true;
        _searched = true;
        _hits = const [];
        _nextCursor = null;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final page = await ref
          .read(contentRelatedApiProvider)
          .search(
            kind: widget.kind,
            query: q,
            exclude: widget.excludeIds,
            cursor: reset ? null : _nextCursor,
          );
      if (!mounted || seq != _seq) return;
      setState(() {
        _hits = reset ? page.items : [..._hits, ...page.items];
        _nextCursor = page.nextCursor;
        _loading = false;
        _loadingMore = false;
      });
    } on Object {
      if (mounted && seq == _seq) {
        setState(() {
          if (reset) _hits = const [];
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  double _sheetHeight(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return (h * 0.72).clamp(320.0, 640.0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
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
                      l10n.contentRelatedSearchTitle(
                        contentRelatedKindLabel(l10n, widget.kind),
                      ),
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: FTextField(
                control: FTextFieldControl.managed(controller: _queryCtrl),
                hint: l10n.contentRelatedSearchHint,
                textInputAction: TextInputAction.search,
                prefixBuilder: (context, style, variants) =>
                    FTextField.prefixIconBuilder(
                      context,
                      style,
                      variants,
                      const Icon(FLucideIcons.search),
                    ),
                onSubmit: (_) {
                  _debounce?.cancel();
                  _search(reset: true);
                },
              ),
            ),
            const Divider(height: 1),
            if (_loading)
              const Expanded(
                child: Center(child: FCircularProgress(size: .sm)),
              )
            else if (_searched && _hits.isEmpty)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.contentRelatedSearchEmpty,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  itemCount: _hits.length + (_loadingMore ? 1 : 0),
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 24),
                  itemBuilder: (context, i) {
                    if (i >= _hits.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: FCircularProgress(size: .sm)),
                      );
                    }
                    final hit = _hits[i];
                    final detail = hit.slug?.trim();
                    return Semantics(
                      button: true,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(hit),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        hit.title,
                                        style: theme.typography.body.sm
                                            .copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      if (detail != null &&
                                          detail.isNotEmpty) ...[
                                        const Gap(2),
                                        Text(
                                          detail,
                                          style: theme.typography.body.sm
                                              .copyWith(
                                            color: theme.colors.mutedForeground,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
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
