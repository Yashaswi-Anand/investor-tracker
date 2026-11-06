import 'dart:math' as math;

/// A dotted version number, compared numerically part by part.
///
/// String comparison gets this wrong in the way that matters for a forced
/// update: "1.10.0" sorts before "1.9.0" as text, which would lock out every
/// user on the newer build. Missing parts count as zero, so "1.2" equals
/// "1.2.0". A build suffix ("+14") or pre-release tag ("-beta") is ignored.
final class AppVersion implements Comparable<AppVersion> {
  const AppVersion._(this.parts);

  final List<int> parts;

  /// The version in [raw], or null if it is not a dotted number.
  static AppVersion? tryParse(String? raw) {
    if (raw == null) return null;
    final core = raw.trim().split(RegExp('[+-]')).first;
    if (core.isEmpty) return null;
    final parts = <int>[];
    for (final piece in core.split('.')) {
      final number = int.tryParse(piece);
      if (number == null || number < 0) return null;
      parts.add(number);
    }
    return AppVersion._(List.unmodifiable(parts));
  }

  @override
  int compareTo(AppVersion other) {
    final length = math.max(parts.length, other.parts.length);
    for (var i = 0; i < length; i++) {
      final mine = i < parts.length ? parts[i] : 0;
      final theirs = i < other.parts.length ? other.parts[i] : 0;
      if (mine != theirs) return mine.compareTo(theirs);
    }
    return 0;
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;
  bool operator >(AppVersion other) => compareTo(other) > 0;

  /// Trailing zeros dropped, so equal versions hash equally.
  List<int> get _significant {
    var end = parts.length;
    while (end > 0 && parts[end - 1] == 0) {
      end--;
    }
    return parts.sublist(0, end);
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hashAll(_significant);

  @override
  String toString() => parts.join('.');
}
