import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/bekesah_providers.dart';
import '../providers/bekesah_detail_provider.dart';
import '../providers/bekesah_feed_provider.dart';

/// Toggle repost polos. Sembunyikan untuk milik sendiri dan untuk baris repost.
class BekesahRepostButton extends ConsumerStatefulWidget {
  const BekesahRepostButton({
    super.key,
    required this.bekesahId,
    this.compact = false,
  });

  final String bekesahId;
  final bool compact;

  @override
  ConsumerState<BekesahRepostButton> createState() =>
      _BekesahRepostButtonState();
}

class _BekesahRepostButtonState extends ConsumerState<BekesahRepostButton> {
  var _busy = false;
  var _reposted = false;

  Future<void> _toggle() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final isAuth = ref.read(authStatusProvider).value?.isAuth ?? false;
    if (!isAuth) {
      showFToast(context: context, title: Text(l10n.bekesahReactionLogin));
      context.push('/login');
      return;
    }
    setState(() => _busy = true);
    final repo = ref.read(bekesahRepositoryProvider);
    if (_reposted) {
      final result = await repo.unrepost(widget.bekesahId);
      if (!mounted) return;
      setState(() => _busy = false);
      result.match(
        (failure) => _showFailure(failure.message, failure.errorCode),
        (_) {
          setState(() => _reposted = false);
          _refresh();
          showFToast(context: context, title: Text(l10n.bekesahUnreposted));
        },
      );
      return;
    }

    final result = await repo.repost(widget.bekesahId);
    if (!mounted) return;
    setState(() => _busy = false);
    result.match(
      (failure) {
        if (failure.errorCode == 'ALREADY_REPOSTED') {
          setState(() => _reposted = true);
          showFToast(
            context: context,
            title: Text(l10n.bekesahAlreadyReposted),
          );
          return;
        }
        _showFailure(failure.message, failure.errorCode);
      },
      (_) {
        setState(() => _reposted = true);
        _refresh();
        unawaited(
          AnalyticsService.instance.logBekesahRepost(
            bekesahId: widget.bekesahId,
          ),
        );
        showFToast(context: context, title: Text(l10n.bekesahReposted));
      },
    );
  }

  void _refresh() {
    ref.invalidate(bekesahFeedProvider);
    ref.invalidate(bekesahDetailProvider(widget.bekesahId));
  }

  void _showFailure(String message, String? code) {
    if (code == 'RATE_LIMITED') {
      showFToast(context: context, title: Text(message));
      return;
    }
    showAppErrorSheet(context, message: message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final label = _reposted ? l10n.bekesahUnrepost : l10n.bekesahRepost;
    final icon = _busy
        ? const FCircularProgress(size: .xs)
        : Icon(
            FLucideIcons.repeat,
            size: 16,
            color: _reposted
                ? theme.colors.primary
                : theme.colors.mutedForeground,
          );

    if (widget.compact) {
      return Semantics(
        button: true,
        label: label,
        child: FTappable(
          onPress: _busy ? null : _toggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const Gap(4),
                Text(
                  label,
                  style: theme.typography.body.xs.copyWith(
                    color: _reposted
                        ? theme.colors.primary
                        : theme.colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return FButton(
      variant: FButtonVariant.outline,
      onPress: _busy ? null : _toggle,
      prefix: icon,
      child: Text(label),
    );
  }
}
