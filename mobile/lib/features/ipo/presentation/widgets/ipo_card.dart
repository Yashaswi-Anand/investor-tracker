import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/gmp_series.dart';
import '../providers/ipo_providers.dart';
import 'ipo_ui.dart';

/// One IPO in the list: what it is, where it stands, and the three numbers
/// people scan for — GMP, price band, minimum investment.
class IpoCard extends ConsumerWidget {
  const IpoCard({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(istTodayProvider);
    final trend = ref.watch(
      gmpTrendsProvider.select((trends) => trends[ipo.slug]),
    );
    final countdown = timelineLabel(l10n, ipo, today);
    final market = MarketColors.of(context);

    return Card(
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
                    child: StatTile(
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
    );
  }

  static String? _deltaNote(AppLocalizations l10n, GmpTrend? trend) {
    final delta = Fmt.delta(trend?.delta);
    return delta == null ? null : l10n.gmpSinceYesterday(delta);
  }
}
