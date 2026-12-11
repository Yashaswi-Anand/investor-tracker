import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/features.dart';
import '../../../../core/router/deep_link_handler.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../app_config/presentation/providers/remote_text.dart';

/// Entry points to the main areas. They use the website's paths, so each
/// opens natively once its screen ships and on the site until then.
class QuickLinks extends ConsumerWidget {
  const QuickLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final links = [
      (
        Icons.view_list_rounded,
        l10n.quickLinkIpos,
        l10n.quickLinkIposHint,
        '/ipo',
      ),
      if (Features.allotmentCheck)
        (
          Icons.verified_rounded,
          l10n.quickLinkAllotment,
          l10n.quickLinkAllotmentHint,
          '/allotment',
        ),
      (
        Icons.article_rounded,
        l10n.quickLinkNews,
        l10n.quickLinkNewsHint,
        '/news',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              ref.remoteText(
                context,
                'quick_links_title',
                l10n.quickLinksTitle,
              ),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (index, (icon, title, hint, path))
                    in links.indexed) ...[
                  if (index > 0) const Divider(indent: 64),
                  ListTile(
                    minTileHeight: 64,
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      foregroundColor: theme.colorScheme.onPrimaryContainer,
                      child: Icon(icon, size: 22),
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(hint),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => unawaited(DeepLinkHandler.open(context, path)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
