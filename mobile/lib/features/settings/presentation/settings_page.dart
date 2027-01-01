import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../config/env.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/router/deep_link_handler.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/motion.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../ads/ad_rules.dart';
import '../../ads/ad_service.dart';
import '../../ads/ad_slot.dart';
import '../../app_config/presentation/providers/app_config_providers.dart';
import '../../app_config/presentation/providers/remote_text.dart';
import '../../app_config/presentation/widgets/remote_logo.dart';
import '../../notifications/presentation/notification_settings_page.dart';
import 'delete_data_page.dart';
import 'settings_providers.dart';

/// The gear on Home: notification switches, light/dark mode, and the
/// version. Sent alerts are behind the bell, not here.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdSlot(placement: AdPlacement.settingsTop),
                for (final (index, section) in [
                  (
                    Icons.palette_outlined,
                    l10n.settingsAppearance,
                    const _ThemeCard(),
                  ),
                  (
                    Icons.translate_rounded,
                    l10n.settingsLanguage,
                    const _LanguageCard(),
                  ),
                  (
                    Icons.notifications_active_outlined,
                    l10n.settingsNotifications,
                    const NotificationSettingsSection(),
                  ),
                  (
                    Icons.support_agent_rounded,
                    l10n.settingsHelpTitle,
                    const _HelpCard(),
                  ),
                  (
                    Icons.shield_outlined,
                    l10n.settingsPrivacy,
                    const _PrivacyCard(),
                  ),
                  (
                    Icons.info_outline_rounded,
                    l10n.settingsAbout,
                    const _AboutCard(),
                  ),
                ].indexed) ...[
                  EntranceFade(
                    index: index,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Heading(icon: section.$1, text: section.$2),
                        section.$3,
                      ],
                    ),
                  ),
                  // After "Help & feedback": away from the switches above it
                  // and from the version row testers tap.
                  if (index == 3)
                    const AdSlot(
                      placement: AdPlacement.settings,
                      margin: EdgeInsets.only(top: 24, bottom: 4),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}

/// System / Light / Dark as three little screens. Before the reader picks,
/// the selection shows what the app is following right now (the server's
/// theme, normally "system").
class _ThemeCard extends ConsumerWidget {
  const _ThemeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spec = ref.watch(activeThemeProvider.select((t) => t.spec));
    final current = ref.watch(themeModeChoiceProvider) ?? AppTheme.mode(spec);
    final choices = [
      (ThemeMode.system, l10n.settingsThemeSystem),
      (ThemeMode.light, l10n.settingsThemeLight),
      (ThemeMode.dark, l10n.settingsThemeDark),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsTheme,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final (index, (mode, label)) in choices.indexed) ...[
                  if (index > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _ThemeOption(
                      mode: mode,
                      label: label,
                      selected: mode == current,
                      onTap: () =>
                          ref.read(themeModeChoiceProvider.notifier).set(mode),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = Motion.reduced(context) ? Duration.zero : Motion.medium;

    return Semantics(
      button: true,
      selected: selected,
      child: Pressable(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              AnimatedContainer(
                duration: duration,
                curve: Motion.enter,
                height: 92,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 2.5 : 1,
                  ),
                  boxShadow: [
                    if (selected)
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: switch (mode) {
                          ThemeMode.light => const _MiniScreen(dark: false),
                          ThemeMode.dark => const _MiniScreen(dark: true),
                          ThemeMode.system => const Row(
                            children: [
                              Expanded(child: _MiniScreen(dark: false)),
                              Expanded(child: _MiniScreen(dark: true)),
                            ],
                          ),
                        },
                      ),
                    ),
                    Positioned(
                      right: 5,
                      bottom: 5,
                      child: AnimatedScale(
                        scale: selected ? 1 : 0,
                        duration: duration,
                        curve: Motion.spring,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: (theme.textTheme.labelLarge ?? const TextStyle())
                    .copyWith(
                      color: selected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tiny drawing of the app in one theme: a header bar and two cards.
class _MiniScreen extends StatelessWidget {
  const _MiniScreen({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final ground = dark
        ? BrandColors.backgroundDark
        : BrandColors.backgroundLight;
    final card = dark ? BrandColors.surfaceDark : Colors.white;
    final accent = dark ? BrandColors.primaryOnDark : BrandColors.primary;
    Widget bar(double width, Color color, {double height = 6}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    return ColoredBox(
      color: ground,
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            bar(26, accent),
            const SizedBox(height: 6),
            for (final width in [1.0, 0.7]) ...[
              FractionallySizedBox(
                widthFactor: width,
                child: Container(
                  height: 18,
                  margin: const EdgeInsets.only(bottom: 5),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Rate and share the app, the FAQs and the way to reach us. The FAQ and
/// contact pages are the website's, opened in the in-app browser like the
/// privacy policy, so there is one copy of each to keep right.
/// The app's language: the phone's, or one picked from [appLanguages].
class _LanguageCard extends ConsumerWidget {
  const _LanguageCard();

  static String _name(String? code, AppLocalizations l10n) => code == null
      ? l10n.settingsLanguageSystem
      : appLanguages.firstWhere((l) => l.$1 == code).$2;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(languageChoiceProvider);
    final scheme = Theme.of(context).colorScheme;
    final picked = await showModalBottomSheet<(String?,)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 12),
            children: [
              for (final code in <String?>[
                null,
                for (final l in appLanguages) l.$1,
              ])
                ListTile(
                  key: ValueKey('language-${code ?? 'system'}'),
                  title: Text(
                    _name(code, l10n),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: code == current
                      ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                      : null,
                  selected: code == current,
                  onTap: () => Navigator.of(sheet).pop((code,)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      ref.read(languageChoiceProvider.notifier).set(picked.$1);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final current = ref.watch(languageChoiceProvider);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const ValueKey('settings-language'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(Icons.translate_rounded, color: scheme.primary),
        title: Text(
          l10n.settingsLanguage,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(_name(current, l10n)),
        trailing: const Icon(Icons.chevron_right_rounded, size: 20),
        onTap: () => unawaited(_pick(context, ref)),
      ),
    );
  }
}

class _HelpCard extends ConsumerWidget {
  const _HelpCard();

  /// The Play listing of the released app, whichever flavour is running:
  /// a dev or staging build has its own package id that the store lacks.
  static Uri playListing(String packageName) {
    final released = packageName.replaceFirst(RegExp(r'\.(dev|staging)$'), '');
    return Uri.https('play.google.com', '/store/apps/details', {
      'id': released,
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final listing = playListing(ref.watch(packageInfoProvider).packageName);

    Widget tile(
      String key,
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap, {
      IconData trailing = Icons.chevron_right_rounded,
    }) => ListTile(
      key: ValueKey(key),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: scheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: Icon(trailing, size: 20),
      onTap: onTap,
    );
    const divider = Divider(height: 1, indent: 16, endIndent: 16);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          tile(
            'settings-share',
            Icons.ios_share_rounded,
            l10n.settingsShareApp,
            l10n.settingsShareAppSubtitle,
            () => unawaited(
              SharePlus.instance.share(
                ShareParams(text: l10n.settingsShareMessage('$listing')),
              ),
            ),
          ),
          divider,
          tile(
            'settings-faq',
            Icons.quiz_outlined,
            l10n.settingsFaq,
            l10n.settingsFaqSubtitle,
            () => DeepLinkHandler.open(context, '/faq'),
            trailing: Icons.open_in_new_rounded,
          ),
          divider,
          tile(
            'settings-support',
            Icons.mail_outline_rounded,
            l10n.settingsSupport,
            l10n.settingsSupportSubtitle,
            () => DeepLinkHandler.open(context, '/contact'),
            trailing: Icons.open_in_new_rounded,
          ),
        ],
      ),
    );
  }
}

/// The privacy policy and terms (the website's pages, in an in-app
/// browser tab), and the way in to deleting what we hold, which Google
/// Play requires to be reachable from inside the app.
class _PrivacyCard extends ConsumerWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget link(
      String key,
      IconData icon,
      String title,
      String subtitle,
      String path,
    ) => ListTile(
      key: ValueKey(key),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: scheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.open_in_new_rounded, size: 20),
      onTap: () => DeepLinkHandler.open(context, path),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          link(
            'settings-privacy-policy',
            Icons.privacy_tip_outlined,
            l10n.settingsPrivacyPolicy,
            l10n.settingsPrivacyPolicySubtitle,
            '/privacy',
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          link(
            'settings-terms',
            Icons.gavel_rounded,
            l10n.settingsTerms,
            l10n.settingsTermsSubtitle,
            '/terms',
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // Only where the law gives the reader this choice, and only while
          // the app shows ads at all.
          if (ref.watch(adChoicesRequiredProvider).value ?? false) ...[
            ListTile(
              key: const ValueKey('settings-ad-choices'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              leading: Icon(Icons.ads_click_rounded, color: scheme.primary),
              title: Text(
                l10n.adChoices,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => unawaited(AdService.showChoices()),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
          ],
          ListTile(
            key: const ValueKey('settings-delete-data'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: Icon(Icons.delete_outline_rounded, color: scheme.error),
            title: Text(
              l10n.deleteDataTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(l10n.deleteDataSubtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const DeleteDataPage()),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends ConsumerStatefulWidget {
  const _AboutCard();

  @override
  ConsumerState<_AboutCard> createState() => _AboutCardState();
}

class _AboutCardState extends ConsumerState<_AboutCard> {
  static const int _tapsForTester = 7;
  int _taps = 0;

  /// Seven taps on the version mark this phone as a tester's, or unmark it;
  /// see adTesterProvider.
  Future<void> _versionTapped() async {
    if (++_taps < _tapsForTester) return;
    _taps = 0;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(adTesterProvider.notifier).toggle();
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ref.read(adTesterProvider) ? l10n.adTesterOn : l10n.adTesterOff,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final info = ref.watch(packageInfoProvider);
    final version = [
      info.version,
      if (info.buildNumber.isNotEmpty) '(${info.buildNumber})',
      if (!Env.isProduction) '· ${Env.flavor.name}',
    ].join(' ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  const RemoteLogo(size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref.remoteText(context, 'app_name', Env.appName),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          l10n.splashTagline,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: const Icon(Icons.verified_outlined),
              title: Text(l10n.settingsVersion),
              subtitle: ref.watch(adTesterProvider)
                  ? Text(l10n.adTesterOn)
                  : null,
              onTap: () => unawaited(_versionTapped()),
              trailing: Text(
                version,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
