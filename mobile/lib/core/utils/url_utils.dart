/// Whether [raw] is an absolute http(s) URL with a host.
///
/// The config can only point at images and pages on the web; a relative
/// path, a `file:` URL or a `javascript:` URL is rejected before it reaches
/// an image loader or the browser.
bool isWebUrl(String? raw) {
  if (raw == null) return false;
  final uri = Uri.tryParse(raw.trim());
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}
