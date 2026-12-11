/// Where the site owner has "Replace GMP with subscription" switched on,
/// page by page. True means GMP is hidden there and subscription shown in
/// its place.
final class GmpVisibility {
  const GmpVisibility({
    this.home = false,
    this.carousel = false,
    this.ipoList = false,
    this.ipoDetail = false,
  });

  /// Every page as it always was: GMP shown.
  static const GmpVisibility none = GmpVisibility();

  /// GMP hidden on every page.
  static const GmpVisibility all = GmpVisibility(
    home: true,
    carousel: true,
    ipoList: true,
    ipoDetail: true,
  );

  /// Home: the top card and the "Live and upcoming" cards.
  final bool home;

  /// Home's carousel slides.
  final bool carousel;

  /// The IPO list: its cards and the GMP sorts.
  final bool ipoList;

  /// One IPO's page: GMP figure, listing estimate, history, share line.
  final bool ipoDetail;

  /// From `site_config/display` (the shape the website writes), or from the
  /// copy saved on the device.
  ///
  /// A page's field that is missing falls back to the single `hideGmp`
  /// switch that came before the per-page ones; with neither, GMP shows.
  factory GmpVisibility.fromJson(Map<String, Object?>? json) {
    if (json == null) return none;
    final legacy = json['hideGmp'] == true;
    bool read(String key) => switch (json[key]) {
      final bool value => value,
      _ => legacy,
    };
    return GmpVisibility(
      home: read('hideGmpHome'),
      carousel: read('hideGmpCarousel'),
      ipoList: read('hideGmpIpoList'),
      ipoDetail: read('hideGmpIpoDetail'),
    );
  }

  Map<String, bool> toJson() => {
    'hideGmpHome': home,
    'hideGmpCarousel': carousel,
    'hideGmpIpoList': ipoList,
    'hideGmpIpoDetail': ipoDetail,
  };

  @override
  bool operator ==(Object other) =>
      other is GmpVisibility &&
      other.home == home &&
      other.carousel == carousel &&
      other.ipoList == ipoList &&
      other.ipoDetail == ipoDetail;

  @override
  int get hashCode => Object.hash(home, carousel, ipoList, ipoDetail);

  @override
  String toString() =>
      'GmpVisibility(home: $home, carousel: $carousel, '
      'ipoList: $ipoList, ipoDetail: $ipoDetail)';
}
