import '../../../../core/result/result.dart';
import '../entities/ipo.dart';

/// The IPO list, and when it was fetched.
final class IpoListSnapshot {
  const IpoListSnapshot({
    required this.ipos,
    required this.fetchedAt,
    this.fromCache = false,
  });

  final List<Ipo> ipos;
  final DateTime fetchedAt;

  /// True when the network failed and this is the last copy on the device.
  final bool fromCache;
}

/// IPO data. The implementation reads the same public, read-only database
/// the website reads.
abstract interface class IpoRepository {
  /// Every IPO (without the heavy detail fields), newest first by open date.
  /// Falls back to the last list saved on the device when offline.
  Future<Result<IpoListSnapshot>> getIpos();

  /// One IPO with its full detail. Offline, falls back to its row from the
  /// saved list, without the detail fields.
  Future<Result<Ipo>> getIpo(String slug);

  /// GMP readings for one IPO, oldest first.
  Future<Result<List<GmpPoint>>> getGmpHistory(String slug);

  /// Subscription readings for one IPO, oldest first.
  Future<Result<List<SubscriptionPoint>>> getSubscriptionHistory(String slug);

  /// The last few days of GMP readings across every IPO, for the list's
  /// deltas and sparklines.
  Future<Result<List<GmpSnapshot>>> getRecentGmpSnapshots();
}
