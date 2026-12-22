import '../entities/ipo.dart';

/// Where a registrar's allotment lookup lives. Kept in step with
/// web/lib/registrars.js, which explains why each one is a single page for
/// every issue: none of them accepts a link that preselects the company.
const _portals = <({List<String> hosts, List<String> names, String url})>[
  (
    hosts: ['kfintech.com'],
    names: ['kfin', 'karvy'],
    url: 'https://ipostatus.kfintech.com/',
  ),
  (
    hosts: ['bigshareonline.com'],
    names: ['bigshare'],
    url: 'https://ipo.bigshareonline.com/IPO_Status.html',
  ),
  (
    // Link Intime until 2025; older issue pages still say so.
    hosts: ['mpms.mufg.com', 'linkintime.co.in'],
    names: ['mufg', 'intime', 'link intime', 'linkintime'],
    url: 'https://in.mpms.mufg.com/Initial_Offer/public-issues.html',
  ),
  (
    hosts: ['skylinerta.com'],
    names: ['skyline'],
    url: 'https://www.skylinerta.com/ipo.php',
  ),
  (
    hosts: ['cameoindia.com'],
    names: ['cameo'],
    url: 'https://ipostatus1.cameoindia.com/',
  ),
  (
    hosts: ['maashitla.com'],
    names: ['maashitla'],
    url: 'https://maashitla.com/allotment-status/public-issues',
  ),
  (
    hosts: ['purvashare.com'],
    names: ['purva'],
    url: 'https://www.purvashare.com/investor-service/ipo-query',
  ),
  (
    hosts: ['masserv.com'],
    names: ['mas services'],
    url: 'https://www.masserv.com/opt.asp',
  ),
];

/// The registrar's allotment status page for [ipo], or null when the
/// registrar is unknown and the issue carries no link of its own.
///
/// The link's host is tried first (it does not get respelled the way a
/// company name does), then the name. An unrecognised registrar falls back
/// to the link as published.
Uri? registrarAllotmentPage(Ipo ipo) {
  final published = Uri.tryParse(ipo.registrarUrl?.trim() ?? '');
  final host = (published?.host ?? '').toLowerCase();
  if (host.isNotEmpty) {
    for (final portal in _portals) {
      if (portal.hosts.any((h) => host == h || host.endsWith('.$h'))) {
        return Uri.parse(portal.url);
      }
    }
  }
  final name = (ipo.registrar ?? '').toLowerCase();
  if (name.isNotEmpty) {
    for (final portal in _portals) {
      if (portal.names.any(name.contains)) return Uri.parse(portal.url);
    }
  }
  final usable =
      published != null &&
      host.isNotEmpty &&
      (published.scheme == 'https' || published.scheme == 'http');
  return usable ? published : null;
}
