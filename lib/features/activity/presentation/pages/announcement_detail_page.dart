import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/external_link.dart';
import '../../../../core/services/analytics_service.dart';

import '../../domain/entities/feed_activity_item.dart';
import '../widgets/announcement_body.dart';
import '../../../../l10n/app_localizations.dart';

/// Halaman detail pengumuman (#102): payload beku dari baris feed.
/// Action (opsional): host SambasKu = deep link in-app (route dikenal),
/// host lain = browser eksternal (#124).
class AnnouncementDetailPage extends StatefulWidget {
  const AnnouncementDetailPage({super.key, required this.announcement});

  final FeedAnnouncement announcement;

  /// Host SambasKu sendiri = kemungkinan besar ada route in-app.
  /// Tetap di Widget supaya #124 test bisa assert tanpa pump State.
  bool get isInAppDeepLink {
    final url = Uri.tryParse(announcement.actionUrl ?? '');
    if (url == null || !url.isScheme('https')) return false;
    final host = url.host.toLowerCase();
    return host == 'sambasku.com' || host == 'www.sambasku.com';
  }

  @override
  State<AnnouncementDetailPage> createState() => _AnnouncementDetailPageState();
}

class _AnnouncementDetailPageState extends State<AnnouncementDetailPage> {
  FeedAnnouncement get announcement => widget.announcement;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      unawaited(
        AnalyticsService.instance.logAnnouncementOpen(
          announcementId: widget.announcement.id,
        ),
      );
    });
  }

  /// Snapshot tujuan tombol: host + label in-app/eksternal (#124).
  /// Host saja - full URL sengaja tidak ditampilkan.
  String _hostSnapshot(BuildContext context) {
    final url = Uri.tryParse(announcement.actionUrl ?? '');
    final host = url?.host.toLowerCase() ?? '';
    if (host.isEmpty) return '';
    return widget.isInAppDeepLink
        ? AppLocalizations.of(context).announcementInAppHost(host)
        : host;
  }

  Future<void> _openAction(BuildContext context) async {
    final url = Uri.tryParse(announcement.actionUrl ?? '');
    if (url == null || !url.isScheme('https')) return;
    if (widget.isInAppDeepLink) {
      // Deep link in-app: route GoRouter (path+query), tanpa keluar app.
      GoRouter.of(
        context,
      ).push(url.path + (url.hasQuery ? '?${url.query}' : ''));
      return;
    }
    // ponytail: cek host whitelist lokal = upgrade saat admin butuh host
    // dinamis; sekarang sinkron manual dengan announcement.validator.ts API.
    await launchExternalUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final canOpen =
        !announcement.expired && (announcement.actionUrl ?? '').isNotEmpty;

    // #134: body_type webview = konten full-bleed. Tanpa judul, padding,
    // dan CTA - konten URL itu sendiri adalah halamannya.
    // #134: appBar pakai judul input - berlaku semua body_type.
    if (announcement.bodyType == AnnouncementBodyType.webview) {
      return FScaffold(
        header: FHeader.nested(
          title: Text(announcement.title),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        ),
        childPad: false,
        child: AnnouncementBody(
          body: announcement.body,
          bodyType: announcement.bodyType,
          maxHeight: double.infinity,
        ),
      );
    }

    return FScaffold(
      header: FHeader.nested(
        // #134: judul input, bukan statis "Pengumuman".
        title: Text(announcement.title),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      childPad: true,
      // CTA di footer: selalu terjangkau walau konten panjang (slot resmi
      // FScaffold.footer). Tanpa action / expired → footer kosong (null).
      footer: canOpen
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FButton(
                      // #124: pembeda visual - in-app (chain) vs eksternal (globe).
                      onPress: () => _openAction(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.isInAppDeepLink
                                ? FLucideIcons.link
                                : FLucideIcons.globe,
                            size: 16,
                          ),
                          const Gap(8),
                          Flexible(
                            child: Text(
                              (announcement.actionLabel ?? '').trim().isNotEmpty
                                  ? announcement.actionLabel!.trim()
                                  : AppLocalizations.of(
                                      context,
                                    ).announcementOpenLink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // #124: snapshot host (bukan full URL) - transparan ke mana
                    // tombol menuju tanpa memenuhi layar.
                    const Gap(6),
                    Text(
                      _hostSnapshot(context),
                      textAlign: TextAlign.center,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      child: ListView(
        // #134: tanpa horizontal - childPad FScaffold sudah 12.
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          if (announcement.expired)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FCard(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        FLucideIcons.clock,
                        size: 16,
                        color: theme.colors.mutedForeground,
                      ),
                      const Gap(8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).announcementExpiredNote,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // html: judul cukup di app bar - WebView menampilkan isi murni
          // apa adanya (konsol menyusun kontennya sendiri). plain/md tetap
          // gaya artikel dengan judul di atas body.
          if (announcement.bodyType != AnnouncementBodyType.html) ...[
            Text(
              announcement.title,
              style: theme.typography.body.xl2.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            const Gap(12),
          ],
          AnnouncementBody(
            body: announcement.body,
            bodyType: announcement.bodyType,
          ),
        ],
      ),
    );
  }
}
