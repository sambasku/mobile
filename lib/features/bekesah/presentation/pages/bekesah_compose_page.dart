import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../../../shared/widgets/markdown/app_markdown_strings.dart';
import '../../../../shared/widgets/markdown/app_markdown_uploader.dart';
import '../../../../shared/widgets/markdown/app_markdown_view.dart';
import '../../../explore/presentation/pages/place_pin_picker_page.dart';
import '../../bekesah_router.dart';
import '../../data/bekesah_providers.dart';
import '../../domain/bekesah_markdown.dart';
import '../providers/bekesah_feed_provider.dart';

enum _PinAction { change, editLabel, remove }

/// Compose Bekesah via fullscreen [MarkdownEditorPage] (toolbar subset + pin).
class BekesahComposePage extends ConsumerStatefulWidget {
  const BekesahComposePage({super.key});

  @override
  ConsumerState<BekesahComposePage> createState() => _BekesahComposePageState();
}

class _BekesahComposePageState extends ConsumerState<BekesahComposePage> {
  final _label = TextEditingController();
  String _markdown = '';
  LatLng? _point;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logBekesahComposeOpen());
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _onPinPressed() async {
    if (_busy) return;
    if (_point == null) {
      await _openMap(showLabelAfter: true);
      return;
    }
    await _showPinActionsSheet();
  }

  Future<void> _openMap({required bool showLabelAfter}) async {
    if (_busy) return;
    final result = await Navigator.of(context, rootNavigator: true)
        .push<PlacePinPick>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PlacePinPickerPage(initial: _point),
          ),
        );
    if (result == null || !mounted) return;
    final picked = result.point;
    var pointChanged = false;
    setState(() {
      if (picked == null) {
        _point = null;
        _label.clear();
        return;
      }
      final previous = _point;
      pointChanged = previous == null ||
          previous.latitude != picked.latitude ||
          previous.longitude != picked.longitude;
      _point = picked;
      if (pointChanged) _label.clear();
    });
    if (picked != null && showLabelAfter && pointChanged) {
      await _showLabelSheet();
    }
  }

  Future<void> _showPinActionsSheet() async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<_PinAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.bekesahLocationChangePin),
                  onPress: () =>
                      Navigator.pop(sheetContext, _PinAction.change),
                ),
                FTile(
                  title: Text(l10n.bekesahLocationEditLabel),
                  onPress: () =>
                      Navigator.pop(sheetContext, _PinAction.editLabel),
                ),
                FTile(
                  title: Text(l10n.bekesahLocationRemovePin),
                  onPress: () =>
                      Navigator.pop(sheetContext, _PinAction.remove),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _PinAction.change:
        await _openMap(showLabelAfter: true);
      case _PinAction.editLabel:
        await _showLabelSheet();
      case _PinAction.remove:
        setState(() {
          _point = null;
          _label.clear();
        });
    }
  }

  Future<void> _showLabelSheet() async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final draft = TextEditingController(text: _label.text);
    try {
      final saved = await showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          return Padding(
            padding: MediaQuery.viewInsetsOf(sheetContext),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FTileGroup(
                      children: [
                        FTile(
                          title: Text(l10n.bekesahLocationLabel),
                          subtitle: Text(l10n.bekesahLocationLabelHint),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FTextField(
                      control: FTextFieldControl.managed(controller: draft),
                      hint: l10n.bekesahLocationLabelHint,
                      maxLength: bekesahLabelMax,
                    ),
                    const SizedBox(height: 8),
                    FButton(
                      onPress: () => Navigator.pop(sheetContext, true),
                      child: Text(l10n.commonSave),
                    ),
                    const SizedBox(height: 6),
                    FButton(
                      variant: .outline,
                      onPress: () => Navigator.pop(sheetContext, false),
                      child: Text(l10n.commonCancel),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
      if (!mounted || saved != true) return;
      setState(() => _label.text = draft.text.trim());
    } finally {
      draft.dispose();
    }
  }

  Future<void> _submit(String markdown) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final issue = validateBekesahDraft(
      body: markdown,
      lat: _point?.latitude,
      lng: _point?.longitude,
      locationLabel: _label.text,
    );
    if (issue != null) {
      await showAppErrorSheet(context, message: _draftMessage(l10n, issue));
      return;
    }

    setState(() {
      _busy = true;
      _markdown = markdown;
    });
    final result = await ref
        .read(bekesahRepositoryProvider)
        .create(
          bodyMarkdown: markdown,
          lat: _point?.latitude,
          lng: _point?.longitude,
          locationLabel: _point == null ? null : _label.text,
        );
    if (!mounted) return;
    setState(() => _busy = false);
    result.match(
      (failure) {
        unawaited(
          AnalyticsService.instance.logBekesahCreateSubmit(success: false),
        );
        if (failure.errorCode == 'RATE_LIMITED') {
          showFToast(context: context, title: Text(failure.message));
          return;
        }
        showAppErrorSheet(context, message: failure.message);
      },
      (card) {
        unawaited(
          AnalyticsService.instance.logBekesahCreateSubmit(
            success: true,
            hasLocation: card.hasLocation,
          ),
        );
        ref.invalidate(bekesahFeedProvider);
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(BekesahRouter.feed.path);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    final point = _point;
    final uploader = ref.watch(appMarkdownImageUploaderProvider(l10n));

    return MarkdownEditorPage(
      title: l10n.bekesahComposeTitle,
      hintText: l10n.bekesahComposeHint,
      initialMarkdown: _markdown,
      hasExternalUnsavedChanges: () =>
          _point != null || _label.text.trim().isNotEmpty,
      onChanged: (md) => _markdown = md,
      strings: appMarkdownStrings(l10n),
      previewBuilder: (_, md) => AppMarkdownView(data: md),
      editorWrapper: (_, child) => KeyboardDismissExclusion(child: child),
      showHeading: false,
      showTable: false,
      showCode: false,
      showHr: false,
      doneLabel: _busy ? l10n.bekesahSending : l10n.bekesahComposeCta,
      onSubmit: _submit,
      onPickAndUploadImage: uploader.buildPickAndUpload(purpose: 'bekesah'),
      trailingTools: [
        Semantics(
          button: true,
          label: point == null
              ? l10n.bekesahLocationAdd
              : l10n.bekesahLocationPinned,
          child: FButton.icon(
            variant: .ghost,
            size: .sm,
            onPress: _busy ? null : _onPinPressed,
            child: Icon(
              FLucideIcons.mapPin,
              size: 18,
              color: point != null ? colors.primary : colors.foreground,
            ),
          ),
        ),
      ],
    );
  }
}

String _draftMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    BekesahDraftCodes.bodyMax => l10n.bekesahValidationBodyMax,
    BekesahDraftCodes.labelMax => l10n.bekesahValidationLabelMax,
    BekesahDraftCodes.latLngPair => l10n.bekesahValidationPair,
    BekesahDraftCodes.coords => l10n.bekesahValidationCoords,
    BekesahDraftCodes.labelNeedsPin => l10n.bekesahValidationLabelNeedsPin,
    BekesahDraftCodes.html => l10n.bekesahValidationHtml,
    BekesahDraftCodes.heading => l10n.bekesahValidationHeading,
    BekesahDraftCodes.imageHost => l10n.bekesahValidationImageHost,
    BekesahDraftCodes.empty => l10n.bekesahValidationEmpty,
    _ => l10n.bekesahSendFailed,
  };
}
