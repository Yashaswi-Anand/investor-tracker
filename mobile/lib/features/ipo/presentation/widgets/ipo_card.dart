import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/gmp_series.dart';
import '../providers/ipo_providers.dart';
import 'ipo_ui.dart';

/// One IPO in the list: what it is, where it stands, and the three numbers
/// people scan for — GMP, price band, minimum investment.
class IpoCard extends ConsumerWidget {
  const IpoCard({required this.ipo, this.hideGmp = false, super.key});

  final Ipo ipo;

  /// Subscription in GMP's place, without the GMP trend (sparkline, change
  /// since yesterday). The page showing the card decides, since the site
  /// owner switches GMP off page by page.
  final bool hideGmp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(istTodayProvider);
    final trend = hideGmp
        ? null
        : ref.watch(gmpTrendsProvider.select((trends) => trends[ipo.slug]));
    final countdown = timelineLabel(l10n, ipo, today);
    final market = MarketColors.of(context);

    return Pressable(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(RoutePaths.ipoDetail(ipo.slug)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CompanyMonogram(name: ipo.displayName),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ipo.displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (trend != null) ...[
                      const SizedBox(width: 12),
                      Sparkline(values: trend.spark),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusPill(status: ipo.status),
                    BoardPill(board: ipo.board),
                    if (countdown != null)
                      Text(
                        countdown.text,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: countdown.urgent
                              ? market.down
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      )
                    else if (ipo.openDate != null)
                      Text(
                        '${Fmt.date(ipo.openDate)} – ${Fmt.date(ipo.closeDate)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: hideGmp
                          ? StatTile(
                              label: l10n.labelSubscription,
                              child: SubscriptionValue(ipo: ipo),
                            )
                          : StatTile(
                              label: l10n.labelGmp,
                              note: _deltaNote(l10n, trend),
                              child: GmpValue(ipo: ipo),
                            ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: l10n.labelPriceBand,
                        child: Text(priceBand(ipo)),
                      ),
                    ),
                    Expanded(
                      child: ipo.listingPrice != null
                          ? StatTile(
                              label: l10n.labelListedAt,
                              note: ipo.listingGainPct == null
                                  ? null
                                  : Fmt.percent(ipo.listingGainPct),
                              child: Text(Fmt.inr(ipo.listingPrice)),
                            )
                          : StatTile(
                              label: l10n.labelMinInvestment,
                              note: ipo.minLots > 1
                                  ? minLotsNote(l10n, ipo)
                                  : null,
                              child: Text(Fmt.inr(ipo.minInvestment)),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String? _deltaNote(AppLocalizations l10n, GmpTrend? trend) {
    final delta = Fmt.delta(trend?.delta);
    return delta == null ? null : l10n.gmpSinceYesterday(delta);
  }
}

/// The company's first letter on a colour of its own, so a list of names
/// becomes a list of faces. The same name always gets the same colour.
class CompanyMonogram extends StatelessWidget {
  const CompanyMonogram({required this.name, this.size = 40, super.key});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hue = (name.codeUnits.fold(7, (h, c) => h * 31 + c) % 360).toDouble();
    final base = HSLColor.fromAHSL(1, hue, 0.55, isDark ? 0.55 : 0.42);
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              base.toColor(),
              base
                  .withHue((hue + 40) % 360)
                  .withLightness(isDark ? 0.45 : 0.32)
                  .toColor(),
            ],
          ),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.44,
          ),
        ),
      ),
    );
  }
}
