import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/env.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/app_config.dart';
import '../providers/app_config_providers.dart';
import '../providers/remote_text.dart';
import '../widgets/remote_logo.dart';

/// Shown while the device copy of the config is read — a few milliseconds
/// on most launches. Matches the native launch screen, so it reads as one.
class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView>
    with SingleTickerProviderStateMixin {
  // The logo is already on screen (the native launch screen draws it at
  // the same place), so only the name, tagline and bar fade in under it.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  bool _started = false;

  // Reduced motion is read here, not in initState: inherited settings are
  // only available once the element is mounted.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      unawaited(_intro.forward());
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    final rise = Tween(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(fade);

    // Same ground as the system splash a moment ago (launch_colors.xml,
    // which follows the phone's light/dark mode, not the app's theme), so
    // the hand-over has no colour step; the cross-fade into Home covers
    // the change to the app's own background.
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final ground = platformDark
        ? BrandColors.backgroundDark
        : BrandColors.backgroundLight;
    final ink = platformDark ? Colors.white : BrandColors.backgroundDark;

    // Two equal halves around the logo keep it at the exact centre of the
    // window, where the system splash drew the app icon.
    return Scaffold(
      backgroundColor: ground,
      body: Column(
        children: [
          const Expanded(child: SizedBox.shrink()),
          const RemoteLogo(size: 96),
          Expanded(
            child: FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: rise,
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Text(
                      ref.remoteText(context, 'app_name', Env.appName),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        l10n.splashTagline,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: ink.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 120,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          minHeight: 3,
                          color: platformDark
                              ? BrandColors.primaryOnDark
                              : BrandColors.primary,
                          backgroundColor: ink.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                    SizedBox(height: 48 + MediaQuery.paddingOf(context).bottom),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The app is switched off from the server.
class MaintenancePage extends ConsumerWidget {
  const MaintenancePage({required this.info, super.key});

  final MaintenanceInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: MessageView(
          leading: const RemoteLogo(size: 64),
          title: info.title ?? l10n.maintenanceTitle,
          message: info.message ?? l10n.maintenanceMessage,
          actionLabel: l10n.retry,
          // The way out of maintenance is the next config, so "try again"
          // is a refresh, not a restart.
          onAction: () =>
              unawaited(ref.read(appConfigProvider.notifier).refresh()),
        ),
      ),
    );
  }
}

/// This version is below the minimum the server accepts.
class ForceUpdatePage extends ConsumerWidget {
  const ForceUpdatePage({required this.policy, super.key});

  final UpdatePolicy policy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final store = storeUri(
      policy,
      packageName: ref.watch(packageInfoProvider).packageName,
    );
    // No back button of its own: back reaches the router underneath, which
    // leaves the app from its root, and the gate stays in place either way.
    return Scaffold(
      body: SafeArea(
        child: MessageView(
          leading: const RemoteLogo(size: 64),
          title: ref.remoteText(
            context,
            'force_update_title',
            l10n.forceUpdateTitle,
          ),
          message: ref.remoteText(
            context,
            'force_update_message',
            l10n.forceUpdateMessage,
          ),
          actionLabel: l10n.updateNow,
          onAction: () => unawaited(openStore(store)),
        ),
      ),
    );
  }
}

/// A link this build has no screen for.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({required this.onHome, super.key, this.onOpenWebsite});

  final VoidCallback onHome;

  /// Offered when the same path may exist on the website.
  final VoidCallback? onOpenWebsite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: MessageView(
        icon: Icons.link_off_rounded,
        title: l10n.notFoundTitle,
        message: l10n.notFoundMessage,
        actionLabel: l10n.goHome,
        onAction: onHome,
        secondaryLabel: onOpenWebsite == null ? null : l10n.openInBrowser,
        onSecondary: onOpenWebsite,
      ),
    );
  }
}

/// The store page for this app on this platform.
///
/// The config's URL wins; without one, Android falls back to the Play
/// listing for the package and iOS to the website, since an App Store URL
/// needs a numeric id only the config can know.
Uri storeUri(UpdatePolicy policy, {required String packageName}) {
  final configured = switch (defaultTargetPlatform) {
    TargetPlatform.iOS => policy.iosStoreUrl,
    _ => policy.androidStoreUrl,
  };
  if (configured != null) return Uri.parse(configured);
  if (defaultTargetPlatform == TargetPlatform.android) {
    return Uri.https('play.google.com', '/store/apps/details', {
      'id': packageName,
    });
  }
  return Uri.parse(Env.websiteUrl);
}

Future<void> openStore(Uri store) async {
  try {
    await launchUrl(store, mode: LaunchMode.externalApplication);
  } on Object catch (error) {
    debugPrint('Could not open the store: $error');
  }
}
