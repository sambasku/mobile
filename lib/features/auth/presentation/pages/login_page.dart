import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/widgets/app_version_label.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../about/about_router.dart';
import '../../../report_bug/report_bug_router.dart';
import '../../auth_router.dart';
import '../../domain/failures/auth_failure.dart';
import '../providers/auth_login_providers.dart';
import '../providers/auth_status_providers.dart';
import '../models/auth_pending_action.dart';
import '../widgets/apple_auth_button.dart';
import '../widgets/facebook_auth_button.dart';
import '../widgets/github_auth_button.dart';
import '../widgets/google_auth_button.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';

/// Halaman login (email + password). Google/Facebook: tombol di bawah Masuk.
class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authLoginProvider);
    final authStatus = ref.watch(authStatusProvider);
    final status = authStatus.value;
    // Jangan anggap "sudah login" saat logout masih berjalan - kalau tidak,
    // layar cuma spinner lalu redirect HOME tanpa form masuk.
    final alreadyAuth =
        (status?.isAuth ?? false) && !(status?.isLoggingOut ?? false);
    final fromVerifierRelogin =
        GoRouterState.of(context).uri.queryParameters['relogin'] == '1';
    final identifier = useTextEditingController();
    final password = useTextEditingController();
    final logoLoaded = useState(false);
    // Future dibuat sekali: PackageInfo.fromPlatform panggil method channel.
    final versionFuture = useMemoized(PackageInfo.fromPlatform);
    useListenable(identifier);
    useListenable(password);

    final busy = state.isSubmitting;
    final emailLoading = state.pendingAction == AuthPendingAction.email;
    final googleLoading = state.pendingAction == AuthPendingAction.google;
    final facebookLoading = state.pendingAction == AuthPendingAction.facebook;
    final githubLoading = state.pendingAction == AuthPendingAction.github;
    final appleLoading = state.pendingAction == AuthPendingAction.apple;

    // Sudah login → jangan tampilkan form; redirect (router juga jaga)
    ref.listen(authStatusProvider, (_, next) {
      final nextStatus = next.value;
      if (nextStatus == null) return;
      if (nextStatus.isLoggingOut) return;
      if (nextStatus.isAuth && context.mounted) context.go('/');
    });

    // pindah ke HOME begitu sesi tersimpan
    ref.listen(authLoginProvider.select((s) => s.session), (_, next) {
      if (next != null) context.go('/');
    });

    ref.listen(authLoginProvider.select((s) => s.errorCode), (_, code) {
      if (!context.mounted || code == null) return;
      if (code == 'RATE_LIMITED') {
        showFToast(
          context: context,
          title: Text(
            ref.read(authLoginProvider).errorMessage ??
                AppLocalizations.of(context).authRateLimitedFallback,
          ),
        );
        ref.read(authLoginProvider.notifier).clearError();
        return;
      }
      if (code == AuthFailure.googleSignInCanceled ||
          code == AuthFailure.facebookSignInCanceled ||
          code == AuthFailure.githubSignInCanceled ||
          code == AuthFailure.appleSignInCanceled) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).authSignInCanceled),
        );
        ref.read(authLoginProvider.notifier).acknowledgeSocialCancel();
        return;
      }
      // Mode enforce: akun baru dari halaman login tidak boleh lahir tanpa
      // consent. Arahkan ke halaman Daftar yang punya checkbox legal.
      if (code == 'CONSENT_REQUIRED') {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).authRegisterFirst),
        );
        ref.read(authLoginProvider.notifier).clearError();
        context.push(AuthRouter.register.path);
      }
    });

    ref.listen(authLoginProvider.select((s) => s.errorMessage), (_, next) {
      if (next == null || !context.mounted) return;
      final code = ref.read(authLoginProvider).errorCode;
      if (code == 'RATE_LIMITED' ||
          code == 'CONSENT_REQUIRED' ||
          code == AuthFailure.googleSignInCanceled ||
          code == AuthFailure.facebookSignInCanceled ||
          code == AuthFailure.githubSignInCanceled ||
          code == AuthFailure.appleSignInCanceled) {
        return;
      }
      showAppErrorSheet(context, message: next).whenComplete(() {
        if (context.mounted) {
          ref.read(authLoginProvider.notifier).clearError();
        }
      });
    });

    ref.listen(authLoginProvider.select((s) => s.showUnverifiedSheet), (
      _,
      showSheet,
    ) {
      if (showSheet != true || !context.mounted) return;
      ref.read(authLoginProvider.notifier).acknowledgeUnverifiedSheet();
      _showEmailNotVerifiedSheet(context, identifier.text.trim());
    });

    if (alreadyAuth) {
      return const FScaffold(
        childPad: true,
        child: Center(child: FCircularProgress()),
      );
    }

    final canSubmit =
        identifier.text.trim().isNotEmpty && password.text.length >= 8 && !busy;

    void submit() => ref
        .read(authLoginProvider.notifier)
        .submit(email: identifier.text.trim(), password: password.text);

    final topInset = MediaQuery.paddingOf(context).top;

    return FScaffold(
      childPad: true,
      // Tanpa FHeader kosong: hemat tinggi toolbar; info di pojok kanan.
      child: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              mainAxisAlignment: .start,
              crossAxisAlignment: .stretch,
              children: [
                // Status bar saja (bukan tinggi FHeader penuh).
                SizedBox(height: topInset),
                Skeletonizer(
                  enabled: !logoLoaded.value,
                  child: Center(
                    child: BrandMark(
                      size: kBrandMarkHeroSize,
                      frameBuilder:
                          (context, child, frame, wasSynchronouslyLoaded) {
                        if ((wasSynchronouslyLoaded || frame != null) &&
                            !logoLoaded.value) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (context.mounted) logoLoaded.value = true;
                          });
                        }
                        return child;
                      },
                    ),
                  ),
                ),
                const Gap(4),
              if (fromVerifierRelogin) ...[
                FAlert(
                  title: Text(AppLocalizations.of(context).authReloginTitle),
                  subtitle: Text(AppLocalizations.of(context).authReloginBody),
                ),
                const Gap(12),
              ],
              FTextField(
                control: .managed(controller: identifier),
                enabled: !busy,
                label: Text(AppLocalizations.of(context).authIdentifierLabel),
                hint: AppLocalizations.of(context).authIdentifierHint,
                autofillHints: const [
                  AutofillHints.email,
                  AutofillHints.username,
                ],
              ),
              const Gap(12),
              FTextField.password(
                control: .managed(controller: password),
                enabled: !busy,
                label: Text(AppLocalizations.of(context).authPasswordLabel),
                textInputAction: .done,
                onSubmit: canSubmit ? (_) => submit() : null,
              ),
              const Gap(4),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: busy
                      ? null
                      : () => context.push(AuthRouter.forgotPassword.path),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      AppLocalizations.of(context).authForgotPasswordQuestion,
                      style: context.theme.typography.body.xs.copyWith(
                        color: context.theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(8),
              FButton(
                onPress: canSubmit ? submit : null,
                prefix: emailLoading ? const FCircularProgress() : null,
                child: Text(
                  emailLoading
                      ? AppLocalizations.of(context).authSubmitting
                      : AppLocalizations.of(context).authLoginAction,
                ),
              ),
              if ((ref.watch(googleAuthEnabledProvider) &&
                      !state.googleUnavailable) ||
                  (ref.watch(githubAuthEnabledProvider) &&
                      !state.githubUnavailable) ||
                  (ref.watch(facebookAuthEnabledProvider) &&
                      !state.facebookUnavailable) ||
                  (ref.watch(appleAuthEnabledProvider) &&
                      !state.appleUnavailable)) ...[
                const Gap(12),
                const GoogleAuthDivider(),
                const Gap(12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (ref.watch(googleAuthEnabledProvider) &&
                        !state.googleUnavailable)
                      GoogleAuthButton(
                        isLoading: googleLoading,
                        onPress: busy
                            ? null
                            : () => ref
                                  .read(authLoginProvider.notifier)
                                  .submitGoogle(),
                      ),
                    if (ref.watch(googleAuthEnabledProvider) &&
                        !state.googleUnavailable &&
                        ref.watch(githubAuthEnabledProvider) &&
                        !state.githubUnavailable)
                      const Gap(12),
                    if (ref.watch(githubAuthEnabledProvider) &&
                        !state.githubUnavailable)
                      GithubAuthButton(
                        isLoading: githubLoading,
                        onPress: busy
                            ? null
                            : () => ref
                                  .read(authLoginProvider.notifier)
                                  .submitGithub(),
                      ),
                  ],
                ),
                if (ref.watch(facebookAuthEnabledProvider) &&
                    !state.facebookUnavailable) ...[
                  const Gap(12),
                  FacebookAuthButton(
                    label: AppLocalizations.of(context).authFacebookLogin,
                    isLoading: facebookLoading,
                    onPress: busy
                        ? null
                        : () => ref
                              .read(authLoginProvider.notifier)
                              .submitFacebook(),
                  ),
                ],
                if (ref.watch(appleAuthEnabledProvider) &&
                    !state.appleUnavailable) ...[
                  const Gap(12),
                  AppleAuthButton(
                    isLoading: appleLoading,
                    onPress: busy
                        ? null
                        : () =>
                            ref.read(authLoginProvider.notifier).submitApple(),
                  ),
                ],
              ],
              const Gap(12),
              Center(
                child: Column(
                  spacing: 2,
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: busy ? null : () => context.push('/register'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text.rich(
                          TextSpan(
                            style: context.theme.typography.body.sm.copyWith(
                              color: context.theme.colors.foreground,
                            ),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).authNoAccountPrefix,
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).authRegisterAction,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: busy ? null : () => context.go('/'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          AppLocalizations.of(context).authContinueAnonymous,
                          style: context.theme.typography.body.xs.copyWith(
                            color: context.theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: busy
                          ? null
                          : () => context.push(ReportBugRouter.reportBug.path),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          AppLocalizations.of(context).authReportIssue,
                          style: context.theme.typography.body.xs.copyWith(
                            color: context.theme.colors.destructive,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(8),
              AppVersionLabel(future: versionFuture),
            ],
          ),
          ),
          Positioned(
            top: topInset,
            right: 0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: busy ? null : () => context.push(AboutRouter.about.path),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  FLucideIcons.info,
                  size: 20,
                  color: context.theme.colors.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showEmailNotVerifiedSheet(BuildContext context, String email) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      return Material(
        color: Theme.of(sheetContext).colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppLocalizations.of(sheetContext).authEmailUnverifiedTitle,
                  style: theme.typography.body.lg.copyWith(fontWeight: .w600),
                ),
                const Gap(8),
                Text(
                  AppLocalizations.of(sheetContext).authEmailUnverifiedBody,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(16),
                FButton(
                  onPress: () {
                    Navigator.of(sheetContext).pop();
                    context.push(
                      '${AuthRouter.verifyEmail.path}?email=${Uri.encodeComponent(email)}',
                    );
                  },
                  child: Text(AppLocalizations.of(sheetContext).authVerifyNow),
                ),
                const Gap(8),
                FButton(
                  variant: .ghost,
                  onPress: () => Navigator.of(sheetContext).pop(),
                  child: Text(AppLocalizations.of(sheetContext).authLater),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
