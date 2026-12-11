import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gmp_visibility.dart';

/// Display switches the site owner sets in the website's admin, read live.
abstract interface class SiteDisplayDataSource {
  /// "Replace GMP with subscription", per page.
  ///
  /// Emits on every change. A missing document or field shows GMP (see
  /// [GmpVisibility.fromJson] for the older single switch).
  Stream<GmpVisibility> watchGmpVisibility();

  /// Slugs of the IPOs the site owner has hidden from the app and the
  /// website. Emits on every change; a missing document hides nothing.
  Stream<Set<String>> watchHiddenIpos();
}

/// The `slugs` list of a `site_config/hidden_ipos` document, defensively:
/// anything that is not a non-empty string is ignored.
Set<String> hiddenSlugsFromJson(Map<String, Object?>? data) {
  final raw = data?['slugs'];
  if (raw is! List) return const {};
  return {
    for (final slug in raw)
      if (slug is String && slug.trim().isNotEmpty) slug.trim(),
  };
}

/// `site_config/display` in Firestore — the document the website's admin
/// writes and its pages read. Public read; this app never writes it
/// (firebase/firestore.rules).
final class FirestoreSiteDisplayDataSource implements SiteDisplayDataSource {
  FirestoreSiteDisplayDataSource({this._firestore});

  final FirebaseFirestore? _firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  @override
  Stream<GmpVisibility> watchGmpVisibility() => _db
      .collection('site_config')
      .doc('display')
      .snapshots()
      // Offline on a fresh install, Firestore answers from an empty cache
      // with "no such document". That is not the server's answer, so it is
      // skipped rather than taken as "show GMP".
      .where((snap) => snap.exists || !snap.metadata.isFromCache)
      .map((snap) => GmpVisibility.fromJson(snap.data()));

  @override
  Stream<Set<String>> watchHiddenIpos() => _db
      .collection('site_config')
      .doc('hidden_ipos')
      .snapshots()
      // As above: an empty offline cache is not the server saying "none".
      .where((snap) => snap.exists || !snap.metadata.isFromCache)
      .map((snap) => hiddenSlugsFromJson(snap.data()));
}
