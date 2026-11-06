import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/env.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../app_config/domain/entities/app_config.dart';
import '../../../app_config/presentation/providers/app_config_providers.dart';
import '../../../app_config/presentation/providers/remote_text.dart';
import '../../../app_config/presentation/widgets/banner_carousel.dart';
import '../../../app_config/presentation/widgets/home_prompts.dart';
import '../../../app_config/presentation/widgets/remote_logo.dart';
import '../widgets/quick_links.dart';

/// Section ids the home screen can draw, as the config names them.
abstract final class HomeSectionIds {
  static const String banners = 'banners';
  static const String quickLinks = 'quick_links';

  static const Set<String> drawable = {banners, quickLinks};

  /// Used only when a config lists no sections at all.
  static const List<String> defaults = [banners, quickLinks];
}

/// The sections to draw, in the server's order.
final visibleHomeSectionsProvider = Provider<List<String>>((ref) {
  final listed = ref.watch(
    configOrFallbackProvider.select((c) => c.homeSections.isNotEmpty),
  );
  if (!listed) return HomeSectionIds.defaults;
  return ref.watch(homeSectionsProvider(HomeSectionIds.drawable));
});

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sections = ref.watch(visibleHomeSectionsProvider);
    final banners = ref.watch(activeBannersProvider);
    final stale =
        ref.watch(configSyncFailureProvider) != null &&
        ref.watch(configOrFallbackProvider.select((c) => c.origin)) !=
            ConfigOrigin.remote;

    final children = <Widget>[
      if (stale) _StaleNotice(text: l10n.staleConfig),
      for (final id in sections)
        switch (id) {
          HomeSectionIds.banners when banners.isNotEmpty => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: BannerCarousel(banners: banners),
          ),
          HomeSectionIds.quickLinks => const QuickLinks(),
          _ => const SizedBox.shrink(),
        },
    ];

    return HomePrompts(
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 16,
          title: Row(
            children: [
              const RemoteLogo(size: 32),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  ref.remoteText(context, 'app_name', Env.appName),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: () => _refresh(context, ref),
          child: ListView.separated(
            // Always scrollable, so pull-to-refresh works on a short page.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: children.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 20),
            itemBuilder: (context, index) => index == 0
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: ContentWidth(
                      child: Text(
                        ref.remoteText(
                          context,
                          'home_greeting',
                          l10n.homeGreeting,
                        ),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  )
                : ContentWidth(child: children[index - 1]),
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(appConfigProvider.notifier).refresh();
    if (result case Err(:final failure)) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }
}

/// The reader-facing sentence for a failure.
String failureText(AppLocalizations l10n, Failure failure) => switch (failure) {
  NetworkFailure() => l10n.errorNetwork,
  ServerFailure() || ParseFailure() => l10n.errorServer,
  CacheFailure() || UnexpectedFailure() => l10n.errorGeneric,
};

class _StaleNotice extends StatelessWidget {
  const _StaleNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 18,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(color: scheme.onSecondaryContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
