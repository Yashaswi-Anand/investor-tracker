import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'env.dart';

/// Starts Firebase if this build carries the values for the platform it is
/// running on, and reports whether it did.
///
/// Firebase is optional on purpose. Its per-platform app ids exist only after
/// the Android and iOS apps are registered in the Firebase console, and a
/// build made before that must still open — on the REST config and the
/// bundled defaults — rather than crash on the splash screen. Sign-in and
/// saved PANs simply stay unavailable until the values are filled in.
Future<bool> initFirebase() async {
  final options = _optionsForPlatform();
  if (options == null) return false;
  try {
    await Firebase.initializeApp(options: options);
    return true;
  } on Object catch (error) {
    debugPrint('Firebase did not start: $error');
    return false;
  }
}

FirebaseOptions? _optionsForPlatform() {
  if (kIsWeb) return null;
  final (apiKey, appId) = switch (defaultTargetPlatform) {
    TargetPlatform.android => (
      Env.firebaseAndroidApiKey,
      Env.firebaseAndroidAppId,
    ),
    TargetPlatform.iOS => (Env.firebaseIosApiKey, Env.firebaseIosAppId),
    _ => ('', ''),
  };
  if (apiKey.isEmpty || appId.isEmpty || Env.firebaseProjectId.isEmpty) {
    return null;
  }
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: Env.firebaseMessagingSenderId,
    projectId: Env.firebaseProjectId,
    storageBucket: Env.firebaseStorageBucket.isEmpty
        ? null
        : Env.firebaseStorageBucket,
    iosBundleId: defaultTargetPlatform == TargetPlatform.iOS
        ? Env.firebaseIosBundleId
        : null,
  );
}
