import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/remote_image.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../providers/app_config_providers.dart';

/// The app logo: the server's if it set one, the bundled one otherwise.
///
/// Three layers of fallback, so it is never blank: the bundled logo while
/// the remote one loads, the disk-cached remote one offline, and the
/// bundled one again if the URL is broken.
class RemoteLogo extends ConsumerWidget {
  const RemoteLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(configOrFallbackProvider.select((c) => c.logoUrl));
    final label = AppLocalizations.of(context).logoLabel;
    final bundled = Image.asset(
      AppConstants.fallbackLogoAsset,
      width: size,
      height: size,
      semanticLabel: label,
    );
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: RemoteImage(
          url: url,
          fit: BoxFit.contain,
          fallback: bundled,
          semanticLabel: label,
        ),
      ),
    );
  }
}
