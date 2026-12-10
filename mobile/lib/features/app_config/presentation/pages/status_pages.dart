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
    } else {
      unawaited(_intro.forward());
      unawaited(_loop.repeat());
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _loop.dispose();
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
          animation: Listenable.merge([_intro, _loop]),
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
            final text = _phase(0.4, 0.8);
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
                CustomPaint(
                  painter: _MarketBackdrop(
                    progress: _phase(0.1, 0.85, Curves.easeInOut),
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
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                // Sized to fit one line on a typical phone,
                                // so it never leaves one word on its own.
                                child: Text(
                                  l10n.splashTagline,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    letterSpacing: 0.2,
                                    color: _SplashColors.ink.withValues(
                                      alpha: 0.78,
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
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = _SplashColors.ink.withValues(alpha: 0.22),
    );
    canvas.restore();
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
