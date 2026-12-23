import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/features.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/remote_image.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../app_config/domain/entities/app_config.dart';
import '../../../app_config/presentation/providers/app_config_providers.dart';

/// The splash's colours, so the first run reads as one piece with it:
/// splash, then these pages, on the same brand gradient.
abstract final class _Ink {
  static const Color light = Color(0xFF2E728B);
  static const Color ground = Color(0xFF0F5D7A);
  static const Color deep = Color(0xFF0B3F53);
  static const Color ink = Color(0xFFF2F6F7);
  static const Color sky = Color(0xFF52B2D5);
  static const Color mint = Color(0xFF5EE6A8);
  static const Color coral = Color(0xFFFF9A85);
}

/// [t] mapped onto the stretch from [a] to [b], eased.
double _phase(
  double t,
  double a,
  double b, [
  Curve curve = Curves.easeOutCubic,
]) => curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// The first-run introduction. Slides come from the config; without any,
/// the bundled ones are shown in the reader's language. Each slide has
/// its own drawn picture (listings, GMP, allotment) that plays in when the
/// slide arrives and drifts a little faster than the words as it is
/// swiped, so the pages feel layered.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<OnboardingSlide> _slides(AppLocalizations l10n) {
    final remote = ref.watch(
      configOrFallbackProvider.select((c) => c.onboarding),
    );
    if (remote.isNotEmpty) return remote;
    return [
      OnboardingSlide(title: l10n.onboardingTitle1, body: l10n.onboardingBody1),
      OnboardingSlide(title: l10n.onboardingTitle2, body: l10n.onboardingBody2),
      // The allotment slide (onboardingTitle3) is held back until the
      // in-app allotment check is built.
    ];
  }

  /// Where the swipe is, in pages, between whole ones too.
  double get _position {
    if (_controller.hasClients && _controller.position.haveDimensions) {
      return _controller.page ?? _page.toDouble();
    }
    return _page.toDouble();
  }

  Future<void> _finish() async {
    await ref.read(onboardingSeenProvider.notifier).markSeen();
    if (mounted) context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final slides = _slides(l10n);
    final last = _page >= slides.length - 1;
    final ambient = Motion.ambient(context, ref);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _Ink.deep,
      ),
      child: Scaffold(
        backgroundColor: _Ink.deep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_Ink.light, _Ink.ground, _Ink.deep],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
            // Two soft lights that drift as the pages are swiped.
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) =>
                  CustomPaint(painter: _Glow(page: _position)),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                    child: Row(
                      children: [
                        _StepChip(text: '${_page + 1} / ${slides.length}'),
                        const Spacer(),
                        AnimatedOpacity(
                          opacity: last ? 0 : 1,
                          duration: Motion.quick,
                          child: IgnorePointer(
                            ignoring: last,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: _Ink.ink,
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () => unawaited(_finish()),
                              child: Text(l10n.skip),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: slides.length,
                      onPageChanged: (page) => setState(() => _page = page),
                      itemBuilder: (context, index) => AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) => _Slide(
                          slide: slides[index],
                          art: index % 3,
                          offset: index - _position,
                          active: index == _page,
                          ambient: ambient,
                        ),
                      ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < slides.length; i++)
                          AnimatedContainer(
                            duration: Motion.medium,
                            curve: Motion.enter,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _page ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page
                                  ? _Ink.mint
                                  : _Ink.ink.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: Pressable(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: _Ink.ink,
                              foregroundColor: _Ink.deep,
                              elevation: 6,
                              shadowColor: Colors.black.withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              textStyle: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onPressed: last
                                ? () => unawaited(_finish())
                                : () => unawaited(
                                    _controller.nextPage(
                                      duration: Motion.slow,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(last ? l10n.getStarted : l10n.next),
                                const SizedBox(width: 10),
                                Icon(
                                  last
                                      ? Icons.rocket_launch_rounded
                                      : Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "1 / 3" in a frosted pill.
class _StepChip extends StatelessWidget {
  const _StepChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _Ink.ink.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _Ink.ink.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: _Ink.ink,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// One page: the picture, then the words. The picture plays in when the
/// page arrives and, while [ambient], floats gently.
class _Slide extends StatefulWidget {
  const _Slide({
    required this.slide,
    required this.art,
    required this.offset,
    required this.active,
    required this.ambient,
  });

  final OnboardingSlide slide;

  /// Which drawn picture to show when the slide has no image: 0, 1 or 2.
  final int art;

  /// How far this page is from the centre, in pages (negative: to the
  /// left).
  final double offset;
  final bool active;
  final bool ambient;

  @override
  State<_Slide> createState() => _SlideState();
}

class _SlideState extends State<_Slide> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _enter.value = 1;
      return;
    }
    if (widget.active) unawaited(_enter.forward());
    if (widget.ambient) unawaited(_float.repeat());
  }

  @override
  void didUpdateWidget(_Slide old) {
    super.didUpdateWidget(old);
    if (Motion.reduced(context)) return;
    if (widget.active && !old.active) unawaited(_enter.forward(from: 0));
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final o = widget.offset.clamp(-1.0, 1.0);
    final width = MediaQuery.sizeOf(context).width;

    return AnimatedBuilder(
      animation: Listenable.merge([_enter, _float]),
      builder: (context, _) {
        final t = _enter.value;
        final bob = math.sin(_float.value * 2 * math.pi) * 6;
        final Widget art = widget.slide.imageUrl != null
            ? _Glass(
                padding: const EdgeInsets.all(8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: RemoteImage(url: widget.slide.imageUrl),
                  ),
                ),
              )
            : switch (widget.art) {
                0 => _ListingsArt(t: t, l10n: l10n),
                1 => _GmpArt(t: t),
                _ => _AllotmentArt(t: t),
              };
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The picture travels further than the page: parallax.
                  Transform.translate(
                    offset: Offset(o * -width * 0.35, bob),
                    child: Opacity(
                      opacity: (1 - o.abs()).clamp(0.0, 1.0),
                      child: ExcludeSemantics(
                        child: SizedBox(height: 250, child: Center(child: art)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Transform.translate(
                    offset: Offset(
                      o * width * 0.12,
                      14 * (1 - _phase(t, 0.2, 0.7)),
                    ),
                    child: Opacity(
                      opacity: _phase(t, 0.15, 0.6),
                      child: Column(
                        children: [
                          Text(
                            widget.slide.title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: _Ink.ink,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.slide.body,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: _Ink.ink.withValues(alpha: 0.78),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A frosted card on the brand gradient.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: _Ink.ink.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _Ink.ink.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// A rounded placeholder line, standing for text.
class _Bar extends StatelessWidget {
  const _Bar({required this.width, this.height = 8, this.alpha = 0.45});

  final double width;
  final double height;
  final double alpha;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: _Ink.ink.withValues(alpha: alpha),
      borderRadius: BorderRadius.circular(height / 2),
    ),
  );
}

/// Slide one: three IPO cards fanning out, newest in front.
class _ListingsArt extends StatelessWidget {
  const _ListingsArt({required this.t, required this.l10n});

  final double t;
  final AppLocalizations l10n;

  Widget _card(String letter, Color tone, String status, Color statusTone) {
    return _Glass(
      width: 230,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [tone, Color.lerp(tone, _Ink.deep, 0.45)!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Text(
                  letter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Bar(width: 110, height: 10, alpha: 0.9),
                  SizedBox(height: 6),
                  _Bar(width: 70),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusTone.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusTone,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: TextStyle(
                        color: statusTone,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const _Bar(width: 44, height: 10, alpha: 0.7),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fan = _phase(t, 0.1, 0.75, Curves.easeOutBack);
    final rise = _phase(t, 0, 0.5);
    return SizedBox(
      width: 300,
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(-34 * fan, -46 * fan),
            child: Transform.rotate(
              angle: -0.13 * fan,
              child: Opacity(
                opacity: 0.75 * rise,
                child: _card('C', _Ink.coral, l10n.statusListed, _Ink.ink),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(34 * fan, -22 * fan),
            child: Transform.rotate(
              angle: 0.09 * fan,
              child: Opacity(
                opacity: 0.88 * rise,
                child: _card('B', _Ink.sky, l10n.statusUpcoming, _Ink.sky),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(0, 28 + 30 * (1 - rise)),
            child: Opacity(
              opacity: rise,
              child: _card('A', _Ink.mint, l10n.statusOpen, _Ink.mint),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide two: a GMP line climbing to a glowing tip, and subscription bars
/// filling one after another.
class _GmpArt extends StatelessWidget {
  const _GmpArt({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final draw = _phase(t, 0.05, 0.8, Curves.easeInOutCubic);
    return _Glass(
      width: 290,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                Features.gmp
                    ? 'GMP'
                    : AppLocalizations.of(context).labelSubscription,
                style: const TextStyle(
                  color: _Ink.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Opacity(
                opacity: _phase(t, 0.6, 0.9),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _Ink.mint.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.trending_up_rounded,
                    color: _Ink.mint,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            width: double.infinity,
            child: CustomPaint(painter: _RisingLine(progress: draw)),
          ),
          const SizedBox(height: 14),
          for (final (i, (share, tone)) in [
            (0.62, _Ink.sky),
            (0.84, _Ink.ink),
            (1.0, _Ink.mint),
          ].indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(
              children: [
                const _Bar(width: 34, height: 7, alpha: 0.5),
                const SizedBox(width: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(
                      children: [
                        _Bar(width: c.maxWidth, height: 9, alpha: 0.14),
                        Container(
                          width:
                              c.maxWidth *
                              share *
                              _phase(t, 0.3 + i * 0.12, 0.75 + i * 0.12),
                          height: 9,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            gradient: LinearGradient(
                              colors: [tone.withValues(alpha: 0.55), tone],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RisingLine extends CustomPainter {
  _RisingLine({required this.progress});

  final double progress;

  static const _points = [
    0.78,
    0.7,
    0.74,
    0.56,
    0.6,
    0.44,
    0.5,
    0.3,
    0.34,
    0.12,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final guide = Paint()
      ..color = _Ink.ink.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }
    if (progress <= 0) return;

    final pts = [
      for (var i = 0; i < _points.length; i++)
        Offset(size.width * i / (_points.length - 1), size.height * _points[i]),
    ];
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final mid = (a.dx + b.dx) / 2;
      line.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }
    final metric = line.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress);
    final tip = metric.getTangentForOffset(metric.length * progress)!.position;

    final area = Path.from(drawn)
      ..lineTo(tip.dx, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _Ink.mint.withValues(alpha: 0.3),
            _Ink.mint.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = _Ink.mint.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = _Ink.mint,
    );
    canvas
      ..drawCircle(tip, 10, Paint()..color = _Ink.mint.withValues(alpha: 0.25))
      ..drawCircle(tip, 5, Paint()..color = _Ink.ink);
  }

  @override
  bool shouldRepaint(_RisingLine old) => old.progress != progress;
}

/// Slide three: saved PANs ticking off one by one, then a big tick.
class _AllotmentArt extends StatelessWidget {
  const _AllotmentArt({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    final badge = _phase(t, 0.55, 1, Curves.elasticOut);
    final burst = _phase(t, 0.55, 0.95);
    return SizedBox(
      width: 300,
      height: 240,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          _Glass(
            width: 250,
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Opacity(
                    opacity: 0.4 + 0.6 * _phase(t, i * 0.1, 0.3 + i * 0.1),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _Ink.ink.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.badge_outlined,
                            color: _Ink.ink,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Bar(width: 96 - i * 12.0, height: 9, alpha: 0.85),
                            const SizedBox(height: 6),
                            const _Bar(width: 60, height: 7, alpha: 0.4),
                          ],
                        ),
                        const Spacer(),
                        Transform.scale(
                          scale: _phase(
                            t,
                            0.25 + i * 0.12,
                            0.5 + i * 0.12,
                            Curves.easeOutBack,
                          ),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: _Ink.mint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: _Ink.deep,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Confetti thrown out from the badge.
          Positioned(
            right: 0,
            top: -6,
            child: SizedBox(
              width: 84,
              height: 84,
              child: CustomPaint(painter: _Burst(progress: burst)),
            ),
          ),
          Positioned(
            right: 12,
            top: 6,
            child: Transform.scale(
              scale: badge,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [_Ink.mint, Color(0xFF2FBF86)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _Ink.mint.withValues(alpha: 0.5),
                      blurRadius: 22,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: _Ink.deep,
                  size: 36,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Burst extends CustomPainter {
  _Burst({required this.progress});

  final double progress;

  static const _tones = [_Ink.mint, _Ink.sky, _Ink.ink, _Ink.coral];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final centre = size.center(Offset.zero);
    for (var i = 0; i < 12; i++) {
      final angle = i / 12 * 2 * math.pi + 0.3;
      final distance = 30 + 26 * progress + (i.isEven ? 6 : 0);
      final p = centre + Offset(math.cos(angle), math.sin(angle)) * distance;
      canvas.drawCircle(
        p,
        i.isEven ? 3 : 2,
        Paint()
          ..color = _tones[i % _tones.length].withValues(
            alpha: (1 - progress).clamp(0.0, 1.0),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.progress != progress;
}

/// Two soft lights on the gradient that drift as the pages are swiped.
class _Glow extends CustomPainter {
  _Glow({required this.page});

  final double page;

  @override
  void paint(Canvas canvas, Size size) {
    void light(Offset centre, double radius, Color colour, double alpha) {
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colour.withValues(alpha: alpha),
              colour.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: centre, radius: radius)),
      );
    }

    light(
      Offset(size.width * (0.15 + 0.25 * page), size.height * 0.22),
      size.width * 0.75,
      _Ink.sky,
      0.35,
    );
    light(
      Offset(size.width * (0.95 - 0.2 * page), size.height * 0.62),
      size.width * 0.6,
      _Ink.mint,
      0.12,
    );
  }

  @override
  bool shouldRepaint(_Glow old) => old.page != page;
}
