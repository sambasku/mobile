import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/analytics_service.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/interaction_motion.dart';
import 'bejanjang_lok_pack.dart';

/// Sheet unduh peta. Hasil: path paket yang siap dimainkan, atau `null` kalau
/// pengguna batal.
///
/// [installed] + [update] = peta sudah ada, versi baru ditawarkan.
Future<String?> showBejanjangLokPackSheet(
  BuildContext context, {
  required BejanjangLokPackStore store,
  String? installed,
  BejanjangLokPackInfo? update,
}) => showModalBottomSheet<String>(
  context: context,
  sheetAnimationStyle: AppMotion.sheet(context),
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  // Sentuhan di luar sheet tidak boleh membatalkan unduhan tanpa sengaja.
  isDismissible: false,
  enableDrag: false,
  backgroundColor: context.theme.colors.background,
  builder: (_) =>
      BejanjangLokPackSheet(store: store, installed: installed, update: update),
);

class BejanjangLokPackSheet extends StatefulWidget {
  const BejanjangLokPackSheet({
    super.key,
    required this.store,
    this.installed,
    this.update,
  });

  final BejanjangLokPackStore store;
  final String? installed;
  final BejanjangLokPackInfo? update;

  @override
  State<BejanjangLokPackSheet> createState() => _BejanjangLokPackSheetState();
}

class _BejanjangLokPackSheetState extends State<BejanjangLokPackSheet> {
  late BejanjangLokPackInfo? _info = widget.update;
  final _cancel = CancelToken();

  /// Byte diterima. Null = tidak sedang mengunduh.
  int? _received;
  BejanjangLokPackError? _error;

  @override
  void initState() {
    super.initState();
    if (_info == null) unawaited(_loadInfo());
  }

  Future<void> _loadInfo() async {
    try {
      final info = await widget.store.fetchLatest();
      if (mounted) setState(() => _info = info);
    } on BejanjangLokPackException catch (e) {
      _fail(e.reason);
    }
  }

  Future<void> _download(BejanjangLokPackInfo info) async {
    setState(() => _received = 0);
    unawaited(
      AnalyticsService.instance.logBejanjangLokDownloadStart(city: info.city),
    );
    try {
      final path = await widget.store.download(
        info,
        cancelToken: _cancel,
        onProgress: (received) {
          if (mounted) setState(() => _received = received);
        },
      );
      unawaited(
        AnalyticsService.instance.logBejanjangLokDownloadDone(city: info.city),
      );
      // Setelah Batal, sheet masih terpasang selama animasi tutup. Pop kedua
      // akan menutup halaman di bawahnya.
      if (mounted && !_cancel.isCancelled) Navigator.of(context).pop(path);
    } on BejanjangLokPackException catch (e) {
      _fail(e.reason);
    }
  }

  void _fail(BejanjangLokPackError reason) {
    unawaited(
      AnalyticsService.instance.logBejanjangLokDownloadFail(
        city: widget.store.city,
        reason: reason.name,
      ),
    );
    if (!mounted || reason == BejanjangLokPackError.cancelled) return;
    setState(() {
      _received = null;
      _error = reason;
    });
  }

  void _retry() {
    setState(() => _error = null);
    final info = _info;
    unawaited(info == null ? _loadInfo() : _download(info));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final info = _info;
    final received = _received;
    final (title, body) = _texts(l10n);

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _cancel.cancel();
      },
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SvgPicture.asset(
                      'assets/images/explore_covers/permainan_bejanjang_lok.svg',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.typography.body.lg.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Gap(2),
                          Text(
                            body,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(16),
              if (info != null && received != null) ...[
                _Progress(received: received, total: info.size),
                const Gap(16),
              ],
              _buttons(l10n),
            ],
          ),
        ),
      ),
    );
  }

  (String, String) _texts(AppLocalizations l10n) {
    if (_error case final error?) {
      return (
        l10n.bejanjangLokPackFailedTitle,
        switch (error) {
          BejanjangLokPackError.storage => l10n.bejanjangLokPackStorage,
          BejanjangLokPackError.corrupt => l10n.bejanjangLokPackCorrupt,
          BejanjangLokPackError.appOutdated => l10n.bejanjangLokPackOutdated,
          BejanjangLokPackError.unavailable => l10n.bejanjangLokPackUnavailable,
          BejanjangLokPackError.offline ||
          BejanjangLokPackError.cancelled => l10n.bejanjangLokPackOffline,
        },
      );
    }
    if (_received != null) {
      return (
        l10n.bejanjangLokPackDownloading,
        l10n.bejanjangLokPackDownloadingBody,
      );
    }
    return widget.update == null
        ? (l10n.bejanjangLokPackTitle, l10n.bejanjangLokPackBody)
        : (l10n.bejanjangLokPackUpdateTitle, l10n.bejanjangLokPackUpdateBody);
  }

  Widget _buttons(AppLocalizations l10n) {
    final info = _info;
    final installed = widget.installed;
    final downloading = _received != null;
    final secondary = FButton(
      variant: FButtonVariant.outline,
      onPress: () => Navigator.of(context).pop(downloading ? null : installed),
      child: _label(
        downloading
            ? l10n.commonCancel
            : installed != null
            ? l10n.bejanjangLokPackPlayNow
            : _error != null
            ? l10n.errorSheetClose
            : l10n.bejanjangLokPackLater,
      ),
    );
    if (downloading || _error == BejanjangLokPackError.appOutdated) {
      return secondary;
    }
    final primary = _error != null
        ? FButton(onPress: _retry, child: _label(l10n.errorSheetRetry))
        : info == null
        ? FButton(
            onPress: null,
            prefix: const FCircularProgress(),
            child: _label(l10n.bejanjangLokPackDownload),
          )
        : FButton(
            onPress: () => unawaited(_download(info)),
            child: _label(l10n.bejanjangLokPackDownloadSize(_mb(info.size))),
          );
    return Row(
      children: [
        Expanded(child: secondary),
        const Gap(8),
        Expanded(child: primary),
      ],
    );
  }

  /// Isi FButton adalah Row: tanpa Flexible, teks besar meluap.
  Widget _label(String text) =>
      Flexible(child: Text(text, textAlign: TextAlign.center));
}

class _Progress extends StatelessWidget {
  const _Progress({required this.received, required this.total});

  final int received;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final value = (received / total).clamp(0.0, 1.0);
    // Lebar angka tetap supaya teks tidak bergoyang saat angkanya berubah.
    final style = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FDeterminateProgress(
          value: value,
          semanticsLabel: l10n.bejanjangLokPackDownloading,
          // Bawaan 1 detik: batang tertinggal jauh dari angka persennya.
          style: const FDeterminateProgressStyleDelta.delta(
            motion: FDeterminateProgressMotionDelta.delta(
              duration: Duration(milliseconds: 200),
            ),
          ),
        ),
        const Gap(8),
        Row(
          children: [
            Expanded(
              child: Text(
                value == 1
                    ? l10n.bejanjangLokPackVerifying
                    : l10n.bejanjangLokPackProgress(_mb(received), _mb(total)),
                style: style,
              ),
            ),
            const Gap(8),
            Text('${(value * 100).floor()}%', style: style),
          ],
        ),
      ],
    );
  }
}

String _mb(int bytes) => (bytes / 1e6).toStringAsFixed(1).replaceAll('.', ',');
