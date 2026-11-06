import '../../../../core/result/result.dart';
import '../entities/app_config.dart';

/// Source of the server-driven config.
///
/// Where it comes from — Firebase Remote Config or a REST document — is
/// the implementation's business. Callers see one contract: something to
/// show immediately, and a way to ask for something newer.
abstract interface class AppConfigRepository {
  /// The newest config already on the device: the cached server copy, else
  /// the bundled defaults. Never fails and never touches the network, so the
  /// first frame never waits on a server.
  Future<AppConfig> loadLastKnown();

  /// Fetches from the server and, on success, caches it for next launch.
  /// A failure leaves the cache exactly as it was.
  Future<Result<AppConfig>> refresh();
}
