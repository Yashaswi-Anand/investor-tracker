import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/app_constants.dart';

/// Switches the home-screen icon between the sets bundled with the build.
///
/// An icon cannot be downloaded: both platforms only allow choosing among
/// icons compiled into the app. What the server controls is *which* one,
/// and when — so a Diwali icon has to ship in a release before Diwali.
///
/// Platform limits worth knowing:
/// * **Android** swaps enabled activity-aliases. Some launchers take a few
///   seconds to redraw, and some drop a pinned shortcut to the old alias.
///   The swap is made when the app goes to the background, so the task on
///   screen is never the one being disabled.
/// * **iOS** (10.3+) uses alternate icons. The system always shows an alert
///   saying the icon changed and that cannot be suppressed, so the change
///   is made once per festival and only while the app is in front.
abstract interface class LauncherIconService {
  Future<bool> isSupported();

  /// The icon in use, by the names in [AppConstants.bundledLauncherIcons].
  Future<String?> current();

  /// Switches to [name]. Returns false if the platform refused.
  Future<bool> apply(String name);
}

final class MethodChannelLauncherIconService implements LauncherIconService {
  const MethodChannelLauncherIconService({
    this.channel = const MethodChannel(AppConstants.launcherIconChannel),
  });

  final MethodChannel channel;

  bool get _onMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<bool> isSupported() async {
    if (!_onMobile) return false;
    try {
      return await channel.invokeMethod<bool>('isSupported') ?? false;
    } on PlatformException catch (error) {
      debugPrint('Launcher icon support check failed: ${error.message}');
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<String?> current() async {
    if (!_onMobile) return null;
    try {
      return await channel.invokeMethod<String>('current');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> apply(String name) async {
    if (!_onMobile || !AppConstants.bundledLauncherIcons.contains(name)) {
      return false;
    }
    try {
      return await channel.invokeMethod<bool>('setIcon', {'name': name}) ??
          false;
    } on PlatformException catch (error) {
      debugPrint('Launcher icon change refused: ${error.message}');
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
