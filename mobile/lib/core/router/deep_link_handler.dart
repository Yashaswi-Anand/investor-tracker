import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/env.dart';
import '../constants/features.dart';
import 'route_paths.dart';

/// Where a link from the config should go.
sealed class LinkTarget {
  const LinkTarget();
}

/// A screen in the app.
final class InAppTarget extends LinkTarget {
  const InAppTarget(this.location);

  final String location;
}

/// A page on this product's website the app has no screen for yet. Opened
/// in an in-app browser tab: handing it to the system would bounce it
/// straight back into this app once it is the verified handler for the
/// domain.
final class WebsiteTarget extends LinkTarget {
  const WebsiteTarget(this.uri);

  final Uri uri;
}

/// Somebody else's site, opened in the reader's browser.
final class ExternalTarget extends LinkTarget {
  const ExternalTarget(this.uri);

  final Uri uri;
}

/// Opens links that come from the server: banner taps, announcement
/// buttons, and later notifications.
abstract final class DeepLinkHandler {
  /// Classifies [link], or returns null if it should not be followed.
  ///
  /// Accepts an app path ("/allotment") or an http(s) URL. Anything else —
  /// `javascript:`, `file:`, `intent:` — is refused, since it came from a
  /// document edited by hand.
  static LinkTarget? resolve(
    String? link, {
    String websiteUrl = Env.websiteUrl,
  }) {
    final raw = link?.trim();
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    final site = Uri.parse(websiteUrl);

    final bool ownSite;
    if (!uri.hasScheme && raw.startsWith('/')) {
      ownSite = true;
    } else if (uri.scheme == 'https' || uri.scheme == 'http') {
      if (uri.host.isEmpty) return null;
      ownSite = uri.host == site.host;
      if (!ownSite) return ExternalTarget(uri);
    } else {
      return null;
    }

    final path = uri.path.isEmpty ? '/' : uri.path;
    // The allotment check is switched off: an old banner or alert that
    // points at it lands on the IPO list rather than a missing page.
    if (ownSite &&
        !Features.allotmentCheck &&
        (path == '/allotment' || path.startsWith('/allotment/'))) {
      return const InAppTarget(RoutePaths.ipos);
    }
    if (ownSite && RoutePaths.isNative(path)) {
      final query = uri.hasQuery ? '?${uri.query}' : '';
      return InAppTarget('$path$query');
    }
    return WebsiteTarget(
      site.replace(
        path: path,
        query: uri.hasQuery ? uri.query : null,
        fragment: uri.hasFragment ? uri.fragment : null,
      ),
    );
  }

  /// Follows [link]. Returns false if it was refused or nothing opened it.
  static Future<bool> open(BuildContext context, String? link) async {
    final target = resolve(link);
    switch (target) {
      case null:
        debugPrint('Link refused: $link');
        return false;
      case InAppTarget(:final location):
        GoRouter.of(context).go(location);
        return true;
      case WebsiteTarget(:final uri):
        return _launch(uri, LaunchMode.inAppBrowserView);
      case ExternalTarget(:final uri):
        return _launch(uri, LaunchMode.externalApplication);
    }
  }

  static Future<bool> _launch(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } on Object catch (error) {
      debugPrint('Could not open $uri: $error');
      return false;
    }
  }
}
