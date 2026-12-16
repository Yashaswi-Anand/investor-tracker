import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/brand_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import 'ipo_application_charts.dart' show croreLabel;
import 'ipo_ui.dart';

/// The issuer's KPIs, its valuation before and after the issue, and the
/// listed peers its RHP compares it with. All of it is the company's own
/// disclosure, republished; the foot says so.
class KeyIndicatorsCard extends StatelessWidget {
  const KeyIndicatorsCard({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final kpis = ipo.details.kpis;
    final peers = ipo.details.peers;
    if (kpis == null && peers.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SectionCard(
        title: l10n.sectionKeyIndicators,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (kpis != null && kpis.rows.isNotEmpty) _KpiGrid(kpis: kpis),
            if (kpis != null && kpis.hasValuation) ...[
              const SizedBox(height: 18),
              Text(l10n.valuationTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              _Valuation(kpis: kpis),
            ],
            if (peers.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(l10n.peersTitle, style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              _PeerBars(peers: peers),
            ],
            const SizedBox(height: 10),
            Text(
              l10n.kpiFoot,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _kpiLabel(AppLocalizations l10n, String key) => switch (key) {
  'roe' => l10n.kpiRoe,
  'roce' => l10n.kpiRoce,
  'ronw' => l10n.kpiRonw,
  'debt_equity' => l10n.kpiDebtEquity,
  'pat_margin' => l10n.kpiPatMargin,
  'ebitda_margin' => l10n.kpiEbitdaMargin,
  'price_to_book' => l10n.kpiPriceToBook,
  _ => key,
};

String _figure(AppLocalizations l10n, KpiValue? value, KpiUnit? unit) {
  if (value == null) return Fmt.dash;
  if (value.negative) return l10n.kpiNegative;
  final text = Fmt.number(value.value);
  return switch (unit) {
    KpiUnit.percent => '$text%',
    KpiUnit.times => '${text}x',
    null => text,
  };
}

/// "Sep 30, 2026" → "Sep '26"; anything else as published.
String _shortPeriod(String period) {
  final match = RegExp(
    r'^([A-Za-z]{3})\w*\s+\d{1,2},?\s+(\d{4})$',
  ).firstMatch(period.trim());
  return match == null ? period : "${match[1]} '${match[2]!.substring(2)}";
}

/// One tile per KPI: the latest figure large, the earlier one beneath with
/// an arrow for which way it moved.
class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.kpis});

  final Kpis kpis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = MarketColors.of(context);
    final periods = kpis.periods;

    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (i, row) in kpis.rows.indexed)
              SizedBox(
                width: width,
                child: GrowIn(
                  delay: 70.0 * i,
                  run: 600,
                  builder: (context, t) {
                    // The latest period with a figure, then the one before.
                    final filled = [
                      for (var p = 0; p < row.values.length; p++)
                        if (row.values[p] != null) p,
                    ];
                    final latest = filled.isEmpty ? null : filled.first;
                    final earlier = filled.length > 1 ? filled[1] : null;
                    final now = latest == null ? null : row.values[latest];
                    final then = earlier == null ? null : row.values[earlier];
                    final moved = now?.value != null && then?.value != null
                        ? now!.value!.compareTo(then!.value!)
                        : 0;
                    return Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 10),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _kpiLabel(l10n, row.key),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _figure(l10n, now, row.unit),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: (now?.isBelowZero ?? false)
                                      ? market.down
                                      : null,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (latest != null && latest < periods.length)
                                Text(
                                  _shortPeriod(periods[latest]),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              if (then != null &&
                                  earlier! < periods.length) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (moved != 0)
                                      Icon(
                                        moved > 0
                                            ? Icons.arrow_upward_rounded
                                            : Icons.arrow_downward_rounded,
                                        size: 14,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    Expanded(
                                      child: Text(
                                        '${_shortPeriod(periods[earlier])}: '
                                        '${_figure(l10n, then, row.unit)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// EPS, P/E and promoter holding before → after the issue, with the
/// holding drawn as two bars so the dilution is visible at a glance.
class _Valuation extends StatelessWidget {
  const _Valuation({required this.kpis});

  final Kpis kpis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = MarketColors.of(context);

    Widget value(KpiValue? v, KpiUnit? unit, {bool strong = false}) => Text(
      _figure(l10n, v, unit),
      textAlign: TextAlign.end,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
        color: (v?.isBelowZero ?? false) ? market.down : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    TableRow line(String label, (KpiValue?, KpiValue?) pair, KpiUnit? unit) =>
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Text(label, style: theme.textTheme.bodyMedium),
            ),
            value(pair.$1, unit),
            Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            value(pair.$2, unit, strong: true),
          ],
        );

    final holding = kpis.promoterHolding;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {
            0: FlexColumnWidth(1.5),
            1: FlexColumnWidth(),
            2: FixedColumnWidth(28),
            3: FlexColumnWidth(),
          },
          children: [
            TableRow(
              children: [
                const SizedBox.shrink(),
                Text(
                  l10n.valuationPre,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox.shrink(),
                Text(
                  l10n.valuationPost,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            if (kpis.eps case final eps?) line(l10n.valuationEps, eps, null),
            if (kpis.pe case final pe?)
              line(l10n.valuationPe, pe, KpiUnit.times),
            if (holding != null)
              line(l10n.valuationPromoter, holding, KpiUnit.percent),
          ],
        ),
        if (holding != null &&
            holding.$1?.value != null &&
            holding.$2?.value != null) ...[
          const SizedBox(height: 8),
          _HoldingBars(pre: holding.$1!.value!, post: holding.$2!.value!),
        ],
        if (kpis.marketCapCrore case final cap?) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    for (final c in BrandColors.gradient(scheme))
                      c.withValues(alpha: 0.16),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${l10n.valuationMarketCap} · ${croreLabel(cap)}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HoldingBars extends StatelessWidget {
  const _HoldingBars({required this.pre, required this.post});

  final double pre;
  final double post;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BrandColors.gradient(scheme);

    Widget bar(String label, double value, int index) => GrowIn(
      delay: 150.0 * index,
      run: 900,
      builder: (context, t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(
              width: 76,
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Stack(
                  children: [
                    Container(
                      height: 10,
                      color: scheme.surfaceContainerHighest,
                    ),
                    FractionallySizedBox(
                      widthFactor: (value / 100).clamp(0, 1) * t,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: index == 0
                                ? [
                                    colors.first.withValues(alpha: 0.45),
                                    colors.last.withValues(alpha: 0.45),
                                  ]
                                : colors,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 52,
              child: Text(
                '${(value * t).toStringAsFixed(1)}%',
                textAlign: TextAlign.end,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      children: [
        bar(l10n.valuationPre, pre, 0),
        bar(l10n.valuationPost, post, 1),
      ],
    );
  }
}

/// The peers lined up on one figure at a time — P/E, RoNW or EPS — with the
/// issuer's own bar in the brand gradient so it stands out among them.
class _PeerBars extends StatefulWidget {
  const _PeerBars({required this.peers});

  final List<Peer> peers;

  @override
  State<_PeerBars> createState() => _PeerBarsState();
}

enum _PeerMetric { pe, ronw, eps }

class _PeerBarsState extends State<_PeerBars> {
  _PeerMetric _metric = _PeerMetric.pe;

  double? _value(Peer peer) => switch (_metric) {
    _PeerMetric.pe => peer.pe,
    _PeerMetric.ronw => peer.ronw,
    _PeerMetric.eps => peer.epsBasic,
  };

  String _label(AppLocalizations l10n, _PeerMetric metric) => switch (metric) {
    _PeerMetric.pe => l10n.peersPe,
    _PeerMetric.ronw => l10n.peersRonw,
    _PeerMetric.eps => l10n.peersEps,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final market = MarketColors.of(context);
    final colors = BrandColors.gradient(scheme);

    final metrics = [
      for (final m in _PeerMetric.values)
        if (widget.peers.any(
          (p) => switch (m) {
            _PeerMetric.pe => p.pe != null,
            _PeerMetric.ronw => p.ronw != null,
            _PeerMetric.eps => p.epsBasic != null,
          },
        ))
          m,
    ];
    if (metrics.isEmpty) return const SizedBox.shrink();
    if (!metrics.contains(_metric)) _metric = metrics.first;

    final peak = widget.peers
        .map(_value)
        .whereType<double>()
        .map((v) => v.abs())
        .fold<double>(0, math.max);
    final suffix = switch (_metric) {
      _PeerMetric.pe => 'x',
      _PeerMetric.ronw => '%',
      _PeerMetric.eps => '',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_PeerMetric>(
          showSelectedIcon: false,
          segments: [
            for (final m in metrics)
              ButtonSegment(value: m, label: Text(_label(l10n, m))),
          ],
          selected: {_metric},
          onSelectionChanged: (pick) => setState(() => _metric = pick.first),
        ),
        const SizedBox(height: 12),
        for (final (i, peer) in widget.peers.indexed)
          GrowIn(
            // A new key per metric replays the growth when it changes.
            key: ValueKey('${_metric.name}-$i'),
            delay: 90.0 * i,
            run: 800,
            builder: (context, t) {
              final value = _value(peer);
              final fraction = value == null || peak <= 0
                  ? 0.0
                  : (value.abs() / peak).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: peer.name,
                              children: [
                                if (peer.subject)
                                  TextSpan(
                                    text: '  ${l10n.peersThisIpo}',
                                    style: TextStyle(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: peer.subject
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          value == null
                              ? Fmt.dash
                              : '${Fmt.number(double.parse((value * t).toStringAsFixed(2)))}$suffix',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: (value ?? 0) < 0 ? market.down : null,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Stack(
                        children: [
                          Container(
                            height: peer.subject ? 12 : 9,
                            color: scheme.surfaceContainerHighest,
                          ),
                          FractionallySizedBox(
                            widthFactor: fraction * t,
                            child: Container(
                              height: peer.subject ? 12 : 9,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: (value ?? 0) < 0
                                      ? [
                                          market.down,
                                          market.down.withValues(alpha: 0.6),
                                        ]
                                      : peer.subject
                                      ? colors
                                      : [
                                          scheme.outline.withValues(
                                            alpha: 0.55,
                                          ),
                                          scheme.outline.withValues(
                                            alpha: 0.35,
                                          ),
                                        ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (peer.subject &&
                        value == null &&
                        _metric == _PeerMetric.pe)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          l10n.peersNoPe,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
