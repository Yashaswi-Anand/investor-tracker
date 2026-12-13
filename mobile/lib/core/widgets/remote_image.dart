import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';

/// A network image cached on disk, with a quiet placeholder while it loads
/// and [fallback] if it never does.
///
/// The disk cache is what keeps a banner or logo on screen offline: once
/// an image has loaded, it loads from the device until the URL changes.
class RemoteImage extends ConsumerWidget {
  const RemoteImage({
    required this.url,
    super.key,
    this.fit = BoxFit.cover,
    this.fallback,
    this.errorFallback,
    this.overlay,
    this.semanticLabel,
  });

  final String? url;
  final BoxFit fit;
  final Widget? fallback;

  /// Shown if the image fails to load, in place of [fallback].
  final Widget? errorFallback;

  /// Drawn over the image once it has loaded, and only then.
  final Widget? overlay;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeholder = fallback ?? const _Placeholder();
    final source = url;
    if (source == null || !ref.watch(networkImagesEnabledProvider)) {
      return placeholder;
    }
    final image = CachedNetworkImage(
      imageUrl: source,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (_, _) => fallback ?? const _Placeholder(),
      errorWidget: (_, _, _) => errorFallback ?? placeholder,
      imageBuilder: overlay == null
          ? null
          : (_, provider) => Stack(
              fit: StackFit.expand,
              children: [
                Image(image: provider, fit: fit),
                overlay!,
              ],
            ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: image)
        : Semantics(image: true, label: semanticLabel, child: image);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest);
}
