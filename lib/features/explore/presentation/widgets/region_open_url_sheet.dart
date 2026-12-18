import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/external_link.dart';
import '../../../../l10n/app_localizations.dart';

/// Bottom sheet info tautan + aksi buka in-app browser (UTM otomatis).
/// Pola Bejelujor: [DraggableScrollableSheet] + scrollController -
/// swipe turun di isi menutup sheet.
Future<void> showRegionOpenUrlSheet(
  BuildContext context, {
  required String title,
  required Uri uri,
  String? body,
  String? logoUrl,
  String? openButtonLabel,
  Uri? secondaryUri,
  String? secondaryOpenButtonLabel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: true,
    builder: (sheetContext) {
      final maxH = MediaQuery.sizeOf(sheetContext).height;
      // Konten pendek tidak perlu full; max ~70% layar.
      final maxFraction = (0.7).clamp(0.4, 0.9);
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: maxFraction * 0.75,
        minChildSize: 0.28,
        maxChildSize: maxFraction,
        shouldCloseOnMinExtent: true,
        builder: (ctx, scrollController) {
          final l10n = AppLocalizations.of(ctx);
          final theme = ctx.theme;
          final hasLogo = logoUrl != null && logoUrl.trim().isNotEmpty;

          return Material(
            color: Theme.of(ctx).colorScheme.surface,
            child: Column(
              children: [
                const SizedBox(height: 8),
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const SizedBox(width: 36, height: 4),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (hasLogo) ...[
                          Center(
                            child: RegionProviderLogo(
                              url: logoUrl.trim(),
                              size: 112,
                              borderRadius: 12,
                            ),
                          ),
                          const Gap(12),
                        ],
                        Text(
                          title,
                          textAlign:
                              hasLogo ? TextAlign.center : TextAlign.start,
                          style: theme.typography.body.lg.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Gap(4),
                        Text(
                          uri.toString(),
                          textAlign:
                              hasLogo ? TextAlign.center : TextAlign.start,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                        if (body != null && body.trim().isNotEmpty) ...[
                          const Gap(8),
                          Text(
                            body,
                            textAlign:
                                hasLogo ? TextAlign.center : TextAlign.start,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                        // Ruang ekstra supaya scroll-overscroll ke bawah
                        // tetap terasa (tutup sheet) meski konten pendek.
                        SizedBox(height: maxH * 0.08),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FButton(
                          prefix: const Icon(FLucideIcons.externalLink),
                          onPress: () {
                            Navigator.pop(ctx);
                            unawaited(launchInAppBrowserUrl(uri));
                          },
                          child: Text(
                            openButtonLabel ?? l10n.markdownLinkOpenBrowser,
                          ),
                        ),
                        if (secondaryUri != null &&
                            secondaryOpenButtonLabel != null &&
                            secondaryOpenButtonLabel.trim().isNotEmpty) ...[
                          const Gap(8),
                          FButton(
                            variant: FButtonVariant.outline,
                            prefix: const Icon(FLucideIcons.globe),
                            onPress: () {
                              Navigator.pop(ctx);
                              unawaited(launchExternalUrl(secondaryUri));
                            },
                            child: Text(secondaryOpenButtonLabel),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// Logo penyedia: kotak rounded 1:1. Gambar [BoxFit.contain] di dalam
/// (letterbox) supaya rasio aneh tidak terpotong.
class RegionProviderLogo extends StatelessWidget {
  const RegionProviderLogo({
    super.key,
    required this.url,
    this.size = 48,
    this.borderRadius = 8,
    this.showBorder = true,
  });

  final String url;
  final double size;
  final double borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    // Tanpa border: inset lebih tipis biar logo isi kotak.
    final inset = showBorder
        ? (size * 0.08).clamp(2.0, 6.0)
        : (size * 0.04).clamp(1.0, 3.0);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colors.background,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder ? Border.all(color: theme.colors.border) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        // Inset proporsional - logo lebih besar tetap tidak kepotong.
        padding: EdgeInsets.all(inset),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          filterQuality: FilterQuality.medium,
          errorBuilder: (_, _, _) => Icon(
            FLucideIcons.building2,
            size: size * 0.45,
            color: theme.colors.mutedForeground,
          ),
        ),
      ),
    );
  }
}
