/// Features that are built but not ready for readers yet.
///
/// Off means hidden everywhere in the app, and any link to one (a banner,
/// an alert) lands somewhere sensible instead. The website has the same
/// switches in web/lib/config.js (FEATURES); keep the two in step.
abstract final class Features {
  /// The PAN-based allotment check. The allotment *date* in each IPO's
  /// timetable is ordinary information and stays.
  static const bool allotmentCheck = false;
}
