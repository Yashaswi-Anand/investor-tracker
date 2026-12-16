import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/env.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/app_config.dart';
import '../providers/app_config_providers.dart';
import '../providers/remote_text.dart';
import '../widgets/remote_logo.dart';
import '../widgets/update_ui.dart';

/// Shown while the device copy of the config is read, for at least
/// splashMinDurationProvider, so a cold start shows the brand.
///
/// It continues the native launch screen: the same teal ground and the
/// same candles at the same size, dead centre (android/app/src/main/res/
/// drawable/splash_mark.xml). From there the brand gradient fades in, the
/// candles ripple upward one after another, a rising market line draws in
/// behind them and the name settles underneath.
class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  /// The candles' height. Must match splash_mark.xml (about 130dp), or the
  /// hand-over from the native screen jumps.
  static const double markHeight = 130;

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView>
    with TickerProviderStateMixin {
  // One pass through the entrance, then a slow loop for the glow and the
  // progress shimmer while the config is still being read.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  // Slow drift for the specks of light rising behind the mark.
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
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
      _loop.value = 0.25;
      _drift.value = 0.3;
    } else {
      unawaited(_intro.forward());
      unawaited(_loop.repeat());
      unawaited(_drift.repeat());
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
    _drift.dispose();
    super.dispose();
  }

  double _phase(double begin, double end, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_intro.value - begin) / (end - begin)).clamp(0, 1));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = ref.remoteText(context, 'app_name', Env.appName);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: _SplashColors.deep,
      ),
      child: Scaffold(
        backgroundColor: _SplashColors.ground,
        body: AnimatedBuilder(
          animation: Listenable.merge([_intro, _loop, _drift]),
          builder: (context, _) {
            final wave = _loop.value * 2 * math.pi;
            // Each candle rises and settles in turn, oldest first.
            final lifts = [
              for (var i = 0; i < 3; i++)
                math.sin(
                      math.pi *
                          _phase(
                            0.08 + i * 0.13,
                            0.42 + i * 0.13,
                            Curves.easeInOut,
                          ),
                    ) *
                    14,
            ];
            final text = _phase(0.35, 0.7);
            return Stack(
              fit: StackFit.expand,
              children: [
                // The native screen is flat teal; the gradient fades in
                // over it so the hand-over has no step.
                Opacity(
                  opacity: _phase(0, 0.35),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _SplashColors.light,
                          _SplashColors.ground,
                          _SplashColors.deep,
                        ],
                        stops: [0, 0.48, 1],
                      ),
                    ),
                  ),
                ),
                // Two slow lights wandering over the gradient.
                CustomPaint(
                  painter: _Aurora(
                    drift: _drift.value,
                    strength: _phase(0.05, 0.5),
                  ),
                ),
                CustomPaint(
                  painter: _MarketBackdrop(
                    progress: _phase(0.1, 0.85, Curves.easeInOut),
                  ),
                ),
                // Rings pulsing out from the mark, and specks of light
                // rising past it.
                CustomPaint(
                  painter: _Atmosphere(
                    pulse: _loop.value,
                    drift: _drift.value,
                    strength: _phase(0.2, 0.7),
                    markHeight: SplashView.markHeight,
                  ),
                ),
                // A frosted disc behind the candles with a light running
                // round its edge. It grows in around the mark, so the
                // candles themselves never move off the native screen's.
                CustomPaint(
                  painter: _Halo(
                    appear: _phase(0.1, 0.55, Curves.easeOutBack),
                    spin: _loop.value,
                    markHeight: SplashView.markHeight,
                  ),
                ),
                Column(
                  children: [
                    const Expanded(child: SizedBox.shrink()),
                    BrandMark(
                      height: SplashView.markHeight,
                      lifts: lifts,
                      glow: 0.75 + 0.25 * math.sin(wave),
                    ),
                    Expanded(
                      child: Opacity(
                        opacity: text,
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - text)),
                          child: Column(
                            children: [
                              const SizedBox(height: 36),
                              _Wordmark(
                                name: name,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: _SplashColors.ink,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 18),
                              // What the app does, as three chips that pop
                              // in one after another.
                              Semantics(
                                label: l10n.splashTagline,
                                child: ExcludeSemantics(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        for (final (i, (icon, label)) in [
                                          (
                                            Icons.event_rounded,
                                            l10n.splashChipDates,
                                          ),
                                          (
                                            Icons.trending_up_rounded,
                                            l10n.splashChipGmp,
                                          ),
                                          (
                                            Icons.groups_rounded,
                                            l10n.splashChipSubscription,
                                          ),
                                        ].indexed)
                                          _FeatureChip(
                                            icon: icon,
                                            label: label,
                                            show: _phase(
                                              0.45 + i * 0.08,
                                              0.75 + i * 0.08,
                                              Curves.easeOutBack,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              _Shimmer(position: _loop.value),
                              SizedBox(
                                height:
                                    56 + MediaQuery.paddingOf(context).bottom,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The website's --brand-grad and --on-brand. Fixed, not the theme's: the
/// splash continues the native launch screen, which cannot read a theme.
abstract final class _SplashColors {
  static const Color light = Color(0xFF2E728B);
  static const Color ground = Color(0xFF0F5D7A); // launch_colors.xml
  static const Color deep = Color(0xFF0B3F53);
  static const Color ink = Color(0xFFF2F6F7);
  static const Color sky = Color(0xFF52B2D5);
  static const Color mint = Color(0xFF5EE6A8);
}

/// One thing the app does, in a frosted chip; [show] runs 0 to 1 as it
/// pops in.
class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.show,
  });

  final IconData icon;
  final String label;
  final double show;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: show.clamp(0.0, 1.0),
      child: Transform.scale(
        scale: 0.7 + 0.3 * show,
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
          decoration: BoxDecoration(
            color: _SplashColors.ink.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _SplashColors.ink.withValues(alpha: 0.22),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _SplashColors.mint.withValues(alpha: 0.2),
                ),
                child: Icon(icon, size: 14, color: _SplashColors.mint),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: _SplashColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two big soft lights, sky and mint, circling slowly over the gradient.
class _Aurora extends CustomPainter {
  _Aurora({required this.drift, required this.strength});

  final double drift;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;
    final a = drift * 2 * math.pi;
    void light(Offset centre, double radius, Color colour, double alpha) {
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              colour.withValues(alpha: alpha * strength),
              colour.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: centre, radius: radius)),
      );
    }

    light(
      Offset(
        size.width * (0.2 + 0.12 * math.cos(a)),
        size.height * (0.22 + 0.06 * math.sin(a)),
      ),
      size.width * 0.9,
      _SplashColors.sky,
      0.32,
    );
    light(
      Offset(
        size.width * (0.85 + 0.1 * math.sin(a)),
        size.height * (0.66 + 0.05 * math.cos(a)),
      ),
      size.width * 0.7,
      _SplashColors.mint,
      0.13,
    );
  }

  @override
  bool shouldRepaint(_Aurora old) =>
      old.drift != drift || old.strength != strength;
}

/// A frosted disc centred on the mark, with a comet of light running
/// round its rim.
class _Halo extends CustomPainter {
  _Halo({required this.appear, required this.spin, required this.markHeight});

  /// 0 to 1 (may overshoot a little): the disc growing in.
  final double appear;

  /// 0 to 1, looping: where the light is on the rim.
  final double spin;
  final double markHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (appear <= 0) return;
    final centre = size.center(Offset.zero);
    final radius = markHeight * 0.92 * (0.85 + 0.15 * appear);
    final alpha = appear.clamp(0.0, 1.0);
    canvas
      ..drawCircle(
        centre,
        radius,
        Paint()..color = _SplashColors.ink.withValues(alpha: 0.07 * alpha),
      )
      ..drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _SplashColors.ink.withValues(alpha: 0.2 * alpha),
      );
    final rect = Rect.fromCircle(center: centre, radius: radius);
    final start = spin * 2 * math.pi;
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(start)
      ..translate(-centre.dx, -centre.dy);
    canvas.drawArc(
      rect,
      0,
      math.pi * 0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          endAngle: math.pi * 0.9,
          colors: [
            _SplashColors.mint.withValues(alpha: 0),
            _SplashColors.mint.withValues(alpha: 0.9 * alpha),
          ],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Halo old) => old.appear != appear || old.spin != spin;
}

/// Two rings breathing out from the centre of the mark, in turn, and
/// specks of light drifting up the screen.
class _Atmosphere extends CustomPainter {
  _Atmosphere({
    required this.pulse,
    required this.drift,
    required this.strength,
    required this.markHeight,
  });

  /// 0 to 1, looping: where the rings are in their swell.
  final double pulse;

  /// 0 to 1, looping slowly: how far the specks have risen.
  final double drift;

  /// How much of all this shows yet, 0 to 1, as the intro plays.
  final double strength;
  final double markHeight;

  // (x, starting height, size, laps per loop), as fractions of the screen;
  // a whole number of laps, so the loop has no seam.
  static const _specks = [
    (0.08, 0.15, 2.0, 1),
    (0.18, 0.62, 3.0, 2),
    (0.27, 0.35, 1.6, 1),
    (0.36, 0.85, 2.4, 1),
    (0.44, 0.05, 1.8, 2),
    (0.58, 0.5, 2.8, 1),
    (0.66, 0.24, 1.6, 2),
    (0.74, 0.74, 2.2, 1),
    (0.83, 0.42, 3.2, 1),
    (0.91, 0.9, 1.8, 2),
    (0.12, 0.95, 2.6, 2),
    (0.52, 0.18, 2.0, 1),
    (0.96, 0.3, 2.4, 1),
    (0.03, 0.55, 1.6, 1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;
    final centre = size.center(Offset.zero);
    for (var k = 0; k < 2; k++) {
      final t = (pulse + k / 2) % 1;
      final radius = markHeight * (0.7 + 1.1 * t);
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = _SplashColors.ink.withValues(
            alpha: 0.16 * (1 - t) * strength,
          ),
      );
    }
    for (final (x, y0, r, laps) in _specks) {
      final y = (y0 - drift * laps) % 1;
      // Fade in at the bottom and out at the top.
      final edge = math.min(1, math.min(y, 1 - y) * 6).toDouble();
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        r,
        Paint()
          ..color = _SplashColors.ink.withValues(alpha: 0.32 * edge * strength),
      );
    }
  }

  @override
  bool shouldRepaint(_Atmosphere old) =>
      old.pulse != pulse || old.drift != drift || old.strength != strength;
}

/// A faint chart behind everything: a few guide lines and a market line
/// that climbs across the bottom quarter as [progress] runs from 0 to 1.
class _MarketBackdrop extends CustomPainter {
  _MarketBackdrop({required this.progress});

  final double progress;

  // The line's shape, as fractions of the screen: wobbly, but rising. It
  // stays in the bottom quarter, below the name and tagline, so it never
  // runs through the text.
  static const _points = [
    (0.0, 0.94),
    (0.12, 0.925),
    (0.22, 0.935),
    (0.33, 0.9),
    (0.44, 0.91),
    (0.55, 0.865),
    (0.64, 0.875),
    (0.75, 0.825),
    (0.86, 0.81),
    (1.0, 0.76),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final guide = Paint()
      ..color = _SplashColors.ink.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.8 + i * 0.05);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), guide);
    }
    if (progress <= 0) return;

    final line = Path();
    for (var i = 0; i < _points.length; i++) {
      final (x, y) = _points[i];
      final p = Offset(x * size.width, y * size.height);
      i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
    }
    // Reveal left to right by clipping, so the area and line stay in step.
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _SplashColors.sky.withValues(alpha: 0.16),
                _SplashColors.sky.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromLTWH(
                0,
                size.height * 0.76,
                size.width,
                size.height * 0.24,
              ),
            ),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = _SplashColors.mint.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            _SplashColors.sky.withValues(alpha: 0.25),
            _SplashColors.mint.withValues(alpha: 0.75),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.restore();

    // A bright dot riding the line's leading edge: the latest price.
    final tip = _at(progress, size);
    canvas
      ..drawCircle(
        tip,
        12,
        Paint()..color = _SplashColors.mint.withValues(alpha: 0.2),
      )
      ..drawCircle(tip, 5, Paint()..color = _SplashColors.mint);
  }

  /// The point on the line at [fraction] of the way across.
  static Offset _at(double fraction, Size size) {
    for (var i = 1; i < _points.length; i++) {
      final (x1, y1) = _points[i];
      if (fraction <= x1 || i == _points.length - 1) {
        final (x0, y0) = _points[i - 1];
        final f = ((fraction - x0) / (x1 - x0)).clamp(0.0, 1.0);
        return Offset(
          (x0 + (x1 - x0) * f) * size.width,
          (y0 + (y1 - y0) * f) * size.height,
        );
      }
    }
    final (x, y) = _points.last;
    return Offset(x * size.width, y * size.height);
  }

  @override
  bool shouldRepaint(_MarketBackdrop old) => old.progress != progress;
}

/// The app's name, with a leading "IPO" picked out in the brand's sky blue
/// ("IPO Investor"). Any other name, such as a festival one from the
/// server, is shown as it is.
class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.name, required this.style});

  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    const lead = 'IPO ';
    if (!name.startsWith(lead)) return Text(name, style: style);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(
            text: lead,
            style: TextStyle(color: _SplashColors.sky),
          ),
          TextSpan(text: name.substring(lead.length)),
        ],
      ),
      style: style,
    );
  }
}

/// A slim track with a light sweeping along it: busy, without a number.
class _Shimmer extends StatelessWidget {
  const _Shimmer({required this.position});

  final double position;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: 132,
        height: 4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _SplashColors.ink.withValues(alpha: 0.16),
            gradient: LinearGradient(
              begin: Alignment(-3 + position * 6 - 1, 0),
              end: Alignment(-3 + position * 6 + 1, 0),
              colors: [
                _SplashColors.ink.withValues(alpha: 0.16),
                _SplashColors.ink.withValues(alpha: 0.95),
                _SplashColors.ink.withValues(alpha: 0.16),
              ],
            ),
          ),
        ),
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
///
/// The brand's teal ground with the app's mark on top; underneath, a
/// panel that says why, which versions are involved, what updating costs
/// (nothing, and a minute) and the one way forward.
class ForceUpdatePage extends ConsumerWidget {
  const ForceUpdatePage({required this.policy, super.key});

  final UpdatePolicy policy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final info = ref.watch(packageInfoProvider);
    final store = storeUri(policy, packageName: info.packageName);
    final required = policy.minVersion?.toString();

    // No back button of its own: back reaches the router underneath, which
    // leaves the app from its root, and the gate stays in place either way.
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: math.max(280, box.maxHeight * 0.42),
                  child: UpdateHeroGround(
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const UpdateMark(size: 96),
                          if (required != null) ...[
                            const SizedBox(height: 26),
                            UpdatePill(
                              text: '${l10n.updateNewVersion} $required',
                            ),
                          ],
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -26),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: SafeArea(
                      top: false,
                      child: ContentWidth(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              ref.remoteText(
                                context,
                                'force_update_title',
                                l10n.forceUpdateTitle,
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              ref.remoteText(
                                context,
                                'force_update_message',
                                l10n.forceUpdateMessage,
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 22),
                            UpdateVersions(
                              current: info.version,
                              next: required,
                            ),
                            const SizedBox(height: 14),
                            const UpdatePoints(),
                            const SizedBox(height: 22),
                            UpdateButton(
                              label: l10n.updateNow,
                              onPressed: () => unawaited(openStore(store)),
                            ),
                          ],
                        ),
                      ),
                    ),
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
