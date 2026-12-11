import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/gmp_visibility.dart';

/// Display switches the site owner sets in the website's admin, read live.
abstract interface class SiteDisplayDataSource {
  /// "Replace GMP with subscription", per page.
  ///
  /// Emits on every change. A missing document or field shows GMP (see
  /// [GmpVisibility.fromJson] for the older single switch).
  Stream<GmpVisibility> watchGmpVisibility();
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
}
