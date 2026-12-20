import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';

const _kDrawerAnim = Duration(milliseconds: 250);

/// Drawer kanan: filter enum + boolean (checkbox) dari AST.
Future<void> showStatisticFilterDrawer(
  BuildContext context, {
  required String statisticSlug,
  required List<StatisticFilterSpec> specs,
  required Map<String, String> activeFilters,
  required Map<String, List<String>> filterOptions,
  required void Function(Map<String, String> filters) onApply,
}) {
  final l10n = AppLocalizations.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.regionStatisticFilterDrawerTitle,
    transitionDuration: _kDrawerAnim,
    pageBuilder: (context, animation, secondaryAnimation) {
      final width = MediaQuery.sizeOf(context).width;
      final panelWidth = width < 360 ? width * 0.88 : 320.0;
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: context.theme.colors.background,
          elevation: 12,
          child: SafeArea(
            child: SizedBox(
              width: panelWidth,
              height: double.infinity,
              child: _StatisticFilterDrawerPanel(
                statisticSlug: statisticSlug,
                specs: specs,
                activeFilters: activeFilters,
                filterOptions: filterOptions,
                onApply: onApply,
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

@Deprecated('Use showStatisticFilterDrawer')
Future<void> showStatisticEnumFilterDrawer(
  BuildContext context, {
  required String statisticSlug,
  required List<StatisticFilterSpec> specs,
  required Map<String, String> activeFilters,
  required Map<String, List<String>> filterOptions,
  required void Function(String field, String value) onApply,
}) {
  return showStatisticFilterDrawer(
    context,
    statisticSlug: statisticSlug,
    specs: specs,
    activeFilters: activeFilters,
    filterOptions: filterOptions,
    onApply: (filters) {
      for (final entry in filters.entries) {
        onApply(entry.key, entry.value);
      }
    },
  );
}

class _StatisticFilterDrawerPanel extends StatefulWidget {
  const _StatisticFilterDrawerPanel({
    required this.statisticSlug,
    required this.specs,
    required this.activeFilters,
    required this.filterOptions,
    required this.onApply,
  });

  final String statisticSlug;
  final List<StatisticFilterSpec> specs;
  final Map<String, String> activeFilters;
  final Map<String, List<String>> filterOptions;
  final void Function(Map<String, String> filters) onApply;

  @override
  State<_StatisticFilterDrawerPanel> createState() =>
      _StatisticFilterDrawerPanelState();
}

class _StatisticFilterDrawerPanelState extends State<_StatisticFilterDrawerPanel> {
  late Map<String, String> _draft;
  final Map<String, TextEditingController> _searchControllers = {};

  @override
  void initState() {
    super.initState();
    _draft = Map<String, String>.from(widget.activeFilters);
    for (final spec in widget.specs) {
      if (spec.ui != StatisticFilterUi.search) continue;
      _searchControllers[spec.field] = TextEditingController(
        text: _draft[spec.field] ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _searchControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: FHeader.nested(
            title: Text(l10n.regionStatisticFilterDrawerTitle),
            suffixes: [
              FHeaderAction(
                icon: const Icon(FLucideIcons.x, size: 18),
                onPress: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
        const Gap(8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              for (var i = 0; i < widget.specs.length; i++) ...[
                if (i > 0) const Gap(12),
                _section(widget.specs[i]),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: _canReset ? _resetDraft : null,
                  child: Text(l10n.dictFilterReset),
                ),
                const Gap(8),
                FButton(
                  onPress: _dirty ? _commit : null,
                  child: Text(l10n.dictCategoryDrawerApply),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool get _dirty => !mapEquals(_draft, widget.activeFilters);

  bool get _canReset => _draft.isNotEmpty;

  Widget _section(StatisticFilterSpec spec) {
    return switch (spec.ui) {
      StatisticFilterUi.booleanToggle => _booleanSection(spec),
      StatisticFilterUi.enumSingle => _enumSection(spec),
      StatisticFilterUi.search => _searchSection(spec),
    };
  }

  Widget _searchSection(StatisticFilterSpec spec) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final controller = _searchControllers.putIfAbsent(
      spec.field,
      () => TextEditingController(text: _draft[spec.field] ?? ''),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          spec.label,
          style: theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(6),
        FTextField(
          control: FTextFieldControl.managed(
            controller: controller,
            onChange: (value) => _setSearch(spec.field, value.text),
          ),
          hint: l10n.regionStatisticFilterSearchHint(spec.label),
          clearable: (value) => value.text.isNotEmpty,
          prefixBuilder: (context, style, variants) =>
              FTextField.prefixIconBuilder(
                context,
                style,
                variants,
                const Icon(FLucideIcons.search, size: 18),
              ),
        ),
      ],
    );
  }

  void _setSearch(String field, String raw) {
    final trimmed = raw.trim();
    setState(() {
      if (trimmed.isEmpty) {
        _draft.remove(field);
      } else {
        _draft[field] = trimmed;
      }
    });
  }

  Widget _booleanSection(StatisticFilterSpec spec) {
    final checked = _draft[spec.field] == 'true';
    return FTileGroup(
      children: [
        FTile(
          title: Text(spec.label),
          suffix: FCheckbox(
            value: checked,
            onChange: (next) => _setBoolean(spec.field, next),
          ),
        ),
      ],
    );
  }

  Widget _enumSection(StatisticFilterSpec spec) {
    final theme = context.theme;
    final options = widget.filterOptions[spec.field];
    if (options == null || options.isEmpty) return const SizedBox.shrink();
    final active = _draft[spec.field] ?? options.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          spec.label,
          style: theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(6),
        FTileGroup(
          children: [
            for (final value in options)
              FTile(
                title: Text(value),
                suffix: value == active
                    ? Icon(
                        FLucideIcons.check,
                        size: 18,
                        color: theme.colors.primary,
                      )
                    : null,
                onPress: () => _pickEnum(spec.field, value),
              ),
          ],
        ),
      ],
    );
  }

  void _setBoolean(String field, bool next) {
    setState(() {
      if (next) {
        _draft[field] = 'true';
      } else {
        _draft.remove(field);
      }
    });
  }

  void _pickEnum(String field, String value) {
    setState(() => _draft[field] = value);
  }

  void _resetDraft() {
    setState(() {
      _draft = {};
      for (final c in _searchControllers.values) {
        c.clear();
      }
    });
  }

  void _commit() {
    final applied = Map<String, String>.from(_draft);
    final before = widget.activeFilters;
    for (final entry in applied.entries) {
      if (before[entry.key] == entry.value) continue;
      unawaited(
        AnalyticsService.instance.logExploreStatistikFilterApply(
          slug: widget.statisticSlug,
          field: entry.key,
          valueLength: entry.value.length,
        ),
      );
    }
    for (final key in before.keys) {
      if (applied.containsKey(key)) continue;
      unawaited(
        AnalyticsService.instance.logExploreStatistikFilterApply(
          slug: widget.statisticSlug,
          field: key,
          valueLength: 0,
        ),
      );
    }
    widget.onApply(applied);
    Navigator.pop(context);
  }
}