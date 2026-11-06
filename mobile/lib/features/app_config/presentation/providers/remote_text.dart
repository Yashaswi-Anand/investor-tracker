import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_config_providers.dart';

/// Server overrides for the app's own wording.
///
/// The bundled translation is the fallback, not English: a Hindi reader
/// whose override exists only in English sees the bundled Hindi, never a
/// stray English sentence.
extension RemoteText on WidgetRef {
  String remoteText(BuildContext context, String key, String fallback) {
    final language = Localizations.localeOf(context).languageCode;
    final override = watch(configOrFallbackProvider).text(language, key);
    return (override == null || override.trim().isEmpty) ? fallback : override;
  }
}
