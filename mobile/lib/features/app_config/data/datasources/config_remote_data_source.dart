/// A server the config document can be fetched from.
///
/// Two implementations — Firebase Remote Config and a plain REST URL — and
/// the repository does not know which it holds. Choosing one is a build
/// setting (`CONFIG_SOURCE`), so moving between them is not a code change.
abstract interface class ConfigRemoteDataSource {
  /// The raw config document. Throws an `AppException` on any failure.
  Future<Map<String, dynamic>> fetch();
}
