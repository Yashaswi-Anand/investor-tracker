import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import 'motion.dart';

/// Placeholder shapes in the layout of what is loading, with a soft light
/// sweeping across them: the screen keeps its shape while data arrives,
/// instead of a spinner on a blank page.
///
/// Only the bones shimmer: anything else inside should be transparent,
/// so put this inside a card, not around it.
class Skeleton extends StatefulWidget {
  const Skeleton({required this.child, super.key});

  final Widget child;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!Motion.reduced(context)) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: isDark ? 0.09 : 0.07),
      scheme.surface,
    );
    final shine = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: isDark ? 0.17 : 0.02),
      scheme.surface,
    );
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, shine, base],
          stops: const [0.3, 0.5, 0.7],
          transform: _Sweep(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _Sweep extends GradientTransform {
  const _Sweep(this.t);

  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
}

/// One placeholder shape. Its colour is replaced by the shimmer.
class Bone extends StatelessWidget {
  const Bone({
    this.width,
    this.height = 12,
    this.radius = 6,
    this.widthFactor,
    super.key,
  });

  /// A round bone of [size].
  const Bone.circle(double size, {super.key})
    : width = size,
      height = size,
      radius = 999,
      widthFactor = null;

  final double? width;
  final double height;
  final double radius;

  /// A share of the available width, instead of [width].
  final double? widthFactor;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return widthFactor == null
        ? box
        : FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: widthFactor,
            child: box,
          );
  }
}

/// A card-shaped frame for bones, matching the app's cards.
class BoneCard extends StatelessWidget {
  const BoneCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: padding,
      child: Skeleton(child: child),
    ),
  );
}

/// Tells screen readers "Loading" once for everything inside, instead of
/// nothing (or every bone).
class LoadingSemantics extends StatelessWidget {
  const LoadingSemantics({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).loading,
    child: ExcludeSemantics(child: child),
  );
}

/// An IPO card while loading: badge, name, pills and three figures.
class IpoCardSkeleton extends StatelessWidget {
  const IpoCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const BoneCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Bone(width: 40, height: 40, radius: 13),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone(widthFactor: 0.7, height: 16),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Bone(width: 54, height: 22, radius: 11),
                      SizedBox(width: 6),
                      Bone(width: 76, height: 22, radius: 11),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _FigureBones()),
            Expanded(child: _FigureBones()),
            Expanded(child: _FigureBones()),
          ],
        ),
      ],
    ),
  );
}

class _FigureBones extends StatelessWidget {
  const _FigureBones();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Bone(width: 44, height: 10),
      SizedBox(height: 8),
      Bone(width: 72, height: 16),
    ],
  );
}

/// A news story while loading: source line, headline, two lines of text.
class NewsTileSkeleton extends StatelessWidget {
  const NewsTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const BoneCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Bone(width: 140, height: 10),
        SizedBox(height: 12),
        Bone(widthFactor: 1, height: 16),
        SizedBox(height: 8),
        Bone(widthFactor: 0.75, height: 16),
        SizedBox(height: 12),
        Bone(widthFactor: 1, height: 11),
        SizedBox(height: 6),
        Bone(widthFactor: 0.55, height: 11),
      ],
    ),
  );
}

/// A row with an icon tile and three lines, as in the alert history.
class AlertTileSkeleton extends StatelessWidget {
  const AlertTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const BoneCard(
    padding: EdgeInsets.all(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Bone(width: 44, height: 44, radius: 14),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(widthFactor: 0.8, height: 14),
              SizedBox(height: 8),
              Bone(widthFactor: 1, height: 11),
              SizedBox(height: 6),
              Bone(widthFactor: 0.6, height: 11),
              SizedBox(height: 10),
              Bone(width: 90, height: 18, radius: 9),
            ],
          ),
        ),
      ],
    ),
  );
}

/// A settings card of switches while loading.
class SwitchListSkeleton extends StatelessWidget {
  const SwitchListSkeleton({this.rows = 4, super.key});

  final int rows;

  @override
  Widget build(BuildContext context) => LoadingSemantics(
    child: BoneCard(
      child: Column(
        children: [
          for (var i = 0; i < rows; i++) ...[
            if (i > 0) const SizedBox(height: 22),
            const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Bone(widthFactor: 0.5, height: 14),
                      SizedBox(height: 8),
                      Bone(widthFactor: 0.8, height: 10),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Bone(width: 52, height: 30, radius: 15),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}

/// A scrollable column of placeholders, so pull-to-refresh still works
/// while a list loads.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    required this.itemBuilder,
    this.count = 5,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 32),
    this.header,
    super.key,
  });

  final Widget Function(BuildContext context, int index) itemBuilder;
  final int count;
  final EdgeInsetsGeometry padding;
  final Widget? header;

  @override
  Widget build(BuildContext context) => LoadingSemantics(
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        ?header,
        for (var i = 0; i < count; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: itemBuilder(context, i),
          ),
      ],
    ),
  );
}

/// Pull-to-refresh without a spinner: once released, the content gives way
/// to [skeleton] until the new data is in. The skeleton stays at least
/// [minimum], so a fast network does not turn it into a flicker.
class SkeletonRefresh extends StatefulWidget {
  const SkeletonRefresh({
    required this.onRefresh,
    required this.skeleton,
    required this.child,
    this.minimum = const Duration(milliseconds: 700),
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget skeleton;
  final Widget child;
  final Duration minimum;

  @override
  State<SkeletonRefresh> createState() => _SkeletonRefreshState();
}

class _SkeletonRefreshState extends State<SkeletonRefresh> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await Future.wait([
        widget.onRefresh(),
        Future<void>.delayed(widget.minimum),
      ]);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator.noSpinner(
    // The skeleton is the progress, so no spinner. Not a transparent
    // RefreshIndicator: that one arms on the first pixel of any drag, so an
    // ordinary scroll down refreshed the list and threw the reader back to
    // the top.
    onRefresh: _run,
    child: AnimatedSwitcher(
      duration: Motion.reduced(context) ? Duration.zero : Motion.medium,
      child: _busy
          ? KeyedSubtree(
              key: const ValueKey('skeleton'),
              child: widget.skeleton,
            )
          : KeyedSubtree(key: const ValueKey('content'), child: widget.child),
    ),
  );
}
