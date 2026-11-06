import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/deep_link_handler.dart';
import '../../../../core/widgets/remote_image.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/app_banner.dart';

/// The home banners, server-ordered, swiping and auto-advancing.
///
/// Auto-advance stops for good once the reader swipes — they have taken
/// control — and never runs when the system asks for reduced motion.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({
    required this.banners,
    super.key,
    this.autoAdvance = AppConstants.bannerAutoAdvance,
    this.onOpen,
  });

  final List<AppBanner> banners;

  /// Null turns auto-advance off.
  final Duration? autoAdvance;

  /// Replaces the default deep-link handling; for tests.
  final void Function(AppBanner banner)? onOpen;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final PageController _controller = PageController();
  Timer? _timer;
  int _page = 0;
  bool _userTookOver = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void didUpdateWidget(BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= widget.banners.length) {
      _page = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    final interval = widget.autoAdvance;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (interval == null ||
        widget.banners.length < 2 ||
        _userTookOver ||
        reduceMotion) {
      return;
    }
    _timer = Timer.periodic(interval, (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % widget.banners.length;
      unawaited(
        _controller.animateToPage(
          next,
          duration: AppConstants.bannerTransition,
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  void _open(AppBanner banner) {
    final handler = widget.onOpen;
    if (handler != null) {
      handler(banner);
    } else {
      unawaited(DeepLinkHandler.open(context, banner.deepLink));
    }
  }

  @override
  Widget build(BuildContext context) {
    final banners = widget.banners;
    if (banners.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: AppConstants.bannerAspectRatio,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (notification) {
              // A drag, not our own animateToPage.
              if (notification.dragDetails != null && !_userTookOver) {
                _userTookOver = true;
                _timer?.cancel();
              }
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: banners.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                final banner = banners[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _BannerCard(
                    banner: banner,
                    label: l10n.bannerLabel(
                      banner.title,
                      index + 1,
                      banners.length,
                    ),
                    onTap: banner.deepLink == null ? null : () => _open(banner),
                  ),
                );
              },
            ),
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < banners.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? scheme.primary
                          : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.label, this.onTap});

  final AppBanner banner;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: theme.colorScheme.primary,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RemoteImage(url: banner.imageUrl),
                // Text is drawn by the app, so the scrim guarantees it is
                // readable whatever the image behind it looks like.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xCC06232E), Color(0x0006232E)],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 96, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        banner.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      if (banner.subtitle != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          banner.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
