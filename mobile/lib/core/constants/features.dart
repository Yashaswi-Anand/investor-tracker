/// Features that are built but not ready for readers yet.
///
/// Off means hidden everywhere in the app, and any link to one (a banner,
/// an alert) lands somewhere sensible instead. The website has the same
/// switches in web/lib/config.js (FEATURES); keep the two in step.
abstract final class Features {
  /// The PAN-based allotment check. The allotment *date* in each IPO's
  /// timetable is ordinary information and stays.
  static const bool allotmentCheck = false;

  /// Grey market premium (GMP) and everything worked out from it: the
  /// estimated listing price, the expected gain, the GMP history chart, the
  /// GMP sorts and the "High GMP" ranking.
  ///
  /// Off since 23 Dec 2026: the sources stopped publishing a premium and the
  /// stored figures were found to be the issue price, not a premium. While
  /// this is off GMP is hidden on every page whatever the site owner's
  /// per-page switches say, and the app does not ask for GMP history.
  /// The data model is kept so this can be turned back on.
  static const bool gmp = false;
}
