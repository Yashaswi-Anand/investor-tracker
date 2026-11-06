final RegExp _hexDigits = RegExp(r'^[0-9a-fA-F]+$');

/// Parses `#RGB`, `#RRGGBB` or `#AARRGGBB` into an ARGB integer.
///
/// Returns null for anything else, so a typo in the admin panel falls back
/// to the default colour instead of painting the app black.
int? parseHexArgb(String? raw) {
  if (raw == null) return null;
  var hex = raw.trim();
  if (hex.startsWith('#')) hex = hex.substring(1);
  if (!_hexDigits.hasMatch(hex)) return null;
  if (hex.length == 3) {
    hex = hex.split('').map((digit) => '$digit$digit').join();
  }
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return null;
  return int.parse(hex, radix: 16);
}
