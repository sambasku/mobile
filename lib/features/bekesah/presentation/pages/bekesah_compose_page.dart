import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../explore/presentation/pages/place_pin_picker_page.dart';
import '../../bekesah_router.dart';
import '../../data/bekesah_providers.dart';
import '../../domain/bekesah_markdown.dart';
import '../providers/bekesah_feed_provider.dart';

/// Compose Bekesah.
///
/// `markdown_editor_spike` adalah harness DevTool ensiklopedia (judul, cover,
/// tabel). Bekesah menolak heading dan tabel, jadi field-nya multiline biasa
/// plus hint #tag dan tebal.
class BekesahComposePage extends ConsumerStatefulWidget {
  const BekesahComposePage({super.key});

  @override
  ConsumerState<BekesahComposePage> createState() => _BekesahComposePageState();
}

class _BekesahComposePageState extends ConsumerState<BekesahComposePage> {
  final _body = TextEditingController();
  final _label = TextEditingController();
  LatLng? _point;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logBekesahComposeOpen());
  }

  @override
  void dispose() {
    _body.dispose();
    _label.dispose();
    super.dispose();
  }

  Future<void> _openMap() async {
    if (_busy) return;
    final result = await Navigator.of(context, rootNavigator: true)
        .push<PlacePinPick>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PlacePinPickerPage(initial: _point),
          ),
        );
    if (result == null || !mounted) return;
    setState(() {
      _point = result.point;
      if (result.point == null) _label.clear();
    });
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final issue = validateBekesahDraft(
      body: _body.text,
      lat: _point?.latitude,
      lng: _point?.longitude,
      locationLabel: _label.text,
    );
    if (issue != null) {
      showAppErrorSheet(context, message: _draftMessage(l10n, issue));
      return;
    }

    setState(() => _busy = true);
    final result = await ref
        .read(bekesahRepositoryProvider)
        .create(
          bodyMarkdown: _body.text,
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
    final point = _point;

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.bekesahComposeTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _busy ? null : _submit,
            prefix: _busy ? const FCircularProgress() : null,
            child: Text(_busy ? l10n.bekesahSending : l10n.bekesahComposeCta),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _body),
            enabled: !_busy,
            hint: l10n.bekesahComposeHint,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            minLines: 4,
            maxLines: 8,
            maxLength: bekesahBodyMax,
          ),
          const Gap(8),
          FTileGroup(
            children: [
              FTile(
                prefix: const Icon(FLucideIcons.mapPin, size: 18),
                title: Text(
                  point == null
                      ? l10n.bekesahLocationAdd
                      : l10n.bekesahLocationPinned,
                ),
                subtitle: Text(
                  point == null
                      ? l10n.bekesahLocationOptional
                      : '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}',
                ),
                enabled: !_busy,
                onPress: _busy ? null : _openMap,
              ),
            ],
          ),
          if (point != null) ...[
            const Gap(8),
            FTextField(
              control: FTextFieldControl.managed(controller: _label),
              enabled: !_busy,
              label: Text(l10n.bekesahLocationLabel),
              hint: l10n.bekesahLocationLabelHint,
              maxLength: bekesahLabelMax,
            ),
          ],
        ],
      ),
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
