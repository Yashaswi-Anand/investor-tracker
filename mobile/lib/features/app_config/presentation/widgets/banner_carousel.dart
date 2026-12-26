import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/deep_link_handler.dart';
import '../../../../core/widgets/remote_image.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/app_banner.dart';

/// A slide the app draws itself, shown after the server's banners: the
/// carousel sizes, spaces and announces it like a banner.
final class CarouselSlide {
  const CarouselSlide({
    required this.id,
    required this.title,
    required this.child,
    this.onTap,
  });

  /// Stable across rebuilds, so a refreshed list keeps the reader's place.
  final String id;

  /// What a screen reader says for it.
  final String title;
  final Widget child;
  final VoidCallback? onTap;
}

/// The home banners, server-ordered, then any [slides] the app adds;
/// swiping and auto-advancing in a loop.
///
/// A swipe pauses auto-advance while the reader looks, and it picks up
/// again after [resumeAfter] of leaving it alone. It never runs when the
/// system asks for reduced motion.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({
    required this.banners,
    super.key,
    this.slides = const [],
    this.autoAdvance = AppConstants.bannerAutoAdvance,
    this.resumeAfter = const Duration(seconds: 10),
    this.onOpen,
  });

  final List<AppBanner> banners;
  final List<CarouselSlide> slides;

  /// How long auto-advance waits after a swipe before it starts again.
  final Duration resumeAfter;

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
  Timer? _resume;
  int _page = 0;
  bool _paused = false;

  int get _count => widget.banners.length + widget.slides.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void didUpdateWidget(BannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= _count) {
      _page = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _resume?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    final interval = widget.autoAdvance;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (interval == null || _count < 2 || _paused || reduceMotion) {
      return;
    }
    _timer = Timer.periodic(interval, (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _count;
      unawaited(
        _controller.animateToPage(
          next,
          duration: AppConstants.bannerTransition,
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  void _pause() {
    _paused = true;
    _timer?.cancel();
    _resume?.cancel();
    _resume = Timer(widget.resumeAfter, () {
      if (!mounted) return;
      _paused = false;
      _restartTimer();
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
    final slides = widget.slides;
    final count = _count;
    if (count == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: AppConstants.bannerAspectRatio,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (notification) {
              // A drag, not our own animateToPage.
              if (notification.dragDetails != null) _pause();
              return false;
            },
            child: PageView.builder(
              controller: _controller,
              itemCount: count,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) {
                if (index >= banners.length) {
                  final slide = slides[index - banners.length];
                  return Padding(
                    key: ValueKey('slide-${slide.id}'),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Semantics(
                      button: slide.onTap != null,
                      label: l10n.bannerLabel(slide.title, index + 1, count),
                      onTap: slide.onTap,
                      excludeSemantics: true,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            slide.child,
                            Material(
                              type: MaterialType.transparency,
                              child: InkWell(onTap: slide.onTap),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                final banner = banners[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _BannerCard(
                    banner: banner,
                    label: l10n.bannerLabel(banner.title, index + 1, count),
                    onTap: banner.deepLink == null ? null : () => _open(banner),
                  ),
                );
              },
            ),
          ),
        ),
        if (count > 1) ...[
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < count; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      // Not the outline colour: on the light page that is
                      // the background's own shade, and the dots vanish.
                      color: i == _page
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: 0.5),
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
