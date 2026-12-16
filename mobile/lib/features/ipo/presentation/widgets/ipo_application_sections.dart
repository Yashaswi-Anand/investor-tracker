import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/router/deep_link_handler.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/usecases/application_math.dart';
import 'ipo_application_charts.dart';
import 'ipo_ui.dart';

/// The sections that answer "what should I apply for, and what are my
/// odds": allotment chance, application sizes per category, the category
/// book with sNII/bNII and demand in crore, and the offer documents with the
/// registrar's contact. Each renders nothing when its figures are missing.

/// Retail and sHNI lottery odds while they still matter, as gauges.
class AllotmentChanceCard extends StatelessWidget {
  const AllotmentChanceCard({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (l10n.chanceRetail, allotmentChance(ipo)),
      (l10n.chanceShni, allotmentChance(ipo, category: 'nii_small')),
    ].where((row) => row.$2 != null).toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    String word(ChanceLevel level) => switch (level) {
      ChanceLevel.high => l10n.chanceHigh,
      ChanceLevel.good => l10n.chanceGood,
      ChanceLevel.low => l10n.chanceLow,
      ChanceLevel.veryLow => l10n.chanceVeryLow,
    };

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SectionCard(
        title: l10n.sectionAllotmentChance,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (label, chance!)) in rows.indexed)
                  Flexible(
                    child: ChanceGauge(
                      chance: chance,
                      label: label,
                      headline: chance.oneIn == null
                          ? l10n.chanceAll
                          : l10n.chanceOneIn(Fmt.number(chance.oneIn)),
                      word: word(chance.level),
                      delay: 160.0 * i,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            for (final (label, chance!) in rows)
              Text(
                '$label · ${Fmt.times(chance.times)} · '
                '${chance.oneIn == null ? l10n.chanceAll : l10n.chanceOneIn(Fmt.number(chance.oneIn))}',
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 6),
            _Foot(l10n.chanceNoteAll),
          ],
        ),
      ),
    );
  }
}

/// The cheapest and dearest application in each category: a rupee scale
/// coloured by category with a pin per size, then the figures as a table.
class ApplicationSizesCard extends StatelessWidget {
  const ApplicationSizesCard({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final rungs = lotLadder(ipo);
    if (rungs.length < 2) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final sme = ipo.board == IpoBoard.sme;

    String label(LotRungKind kind) => switch (kind) {
      LotRungKind.retailMin => l10n.rungRetailMin,
      LotRungKind.retailMax => l10n.rungRetailMax,
      LotRungKind.individualMin => l10n.rungIndividualMin,
      LotRungKind.shniMin => l10n.rungShniMin,
      LotRungKind.shniMax => l10n.rungShniMax,
      LotRungKind.bhniMin => l10n.rungBhniMin,
    };

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SectionCard(
        title: l10n.sectionApplicationSizes,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LotZoneScale(
              top: math.max(rungs.last.amount * 1.15, shniCap * 1.2),
              ticks: [if (!sme) (retailCap, '₹2L'), (shniCap, '₹10L')],
              zones: _zones(l10n, rungs, sme: sme),
            ),
            const SizedBox(height: 14),
            _Grid(
              header: [
                '',
                l10n.ladderLots,
                l10n.ladderShares,
                l10n.ladderAmount,
              ],
              rows: [
                for (final rung in rungs)
                  [
                    label(rung.kind),
                    Fmt.number(rung.lots),
                    Fmt.number(rung.shares),
                    Fmt.inr(rung.amount.round()),
                  ],
              ],
            ),
            const SizedBox(height: 8),
            _Foot(sme ? l10n.ladderFootSme : l10n.ladderFoot),
          ],
        ),
      ),
    );
  }
}

/// The three stretches of the rupee scale, from the application sizes.
List<ScaleZone> _zones(
  AppLocalizations l10n,
  List<LotRung> rungs, {
  required bool sme,
}) {
  int? lots(LotRungKind kind) {
    for (final r in rungs) {
      if (r.kind == kind) return r.lots;
    }
    return null;
  }

  double? amount(LotRungKind kind) {
    for (final r in rungs) {
      if (r.kind == kind) return r.amount;
    }
    return null;
  }

  String range(int? from, int? to) {
    if (from == null) return '';
    if (to == null || to == from) return l10n.lotsExact(Fmt.number(from));
    return l10n.lotsRange(Fmt.number(from), Fmt.number(to));
  }

  final shniFrom = lots(LotRungKind.shniMin);
  final bhniFrom = lots(LotRungKind.bhniMin);
  final first = sme
      ? (
          name: l10n.zoneIndividual,
          range: range(lots(LotRungKind.individualMin), null),
          // The individual stretch ends halfway to the first NII bid.
          end:
              ((amount(LotRungKind.individualMin) ?? 0) +
                  (amount(LotRungKind.shniMin) ?? retailCap)) /
              2,
        )
      : (
          name: l10n.chanceRetail,
          range: range(
            lots(LotRungKind.retailMin),
            lots(LotRungKind.retailMax),
          ),
          end: retailCap,
        );
  return [
    first,
    if (shniFrom != null)
      (
        name: l10n.chanceShni,
        range: range(shniFrom, lots(LotRungKind.shniMax)),
        end: shniCap,
      ),
    if (bhniFrom != null && bhniFrom != shniFrom)
      (
        name: l10n.zoneBhni,
        range: l10n.lotsFrom(Fmt.number(bhniFrom)),
        end: double.infinity,
      ),
  ];
}

/// A colour per investor category, the same in the donut and the bars.
/// sNII and bNII take NII's colour, drawn lighter.
Color categoryColor(String key) => switch (key) {
  'qib' => const Color(0xFF3B82C4),
  'nii' || 'nii_big' || 'nii_small' => const Color(0xFF9468D2),
  'retail' => const Color(0xFF1FA58A),
  'employee' => const Color(0xFFE0913A),
  _ => const Color(0xFF8A97A0),
};

/// Per-category bids from NSE: a donut of where the money went, then a bar
/// per category (sNII/bNII under NII) in ₹ crore at the top of the band.
class CategoryBookTable extends StatelessWidget {
  const CategoryBookTable({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final book = ipo.details.categoryBook;
    final rows = book?.rows.where((r) => r.bid != null).toList() ?? const [];
    if (book == null || rows.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final inCrore = ipo.priceBandHigh != null;

    String label(String key) => switch (key) {
      'qib' => l10n.catQib,
      'nii' => l10n.catNii,
      'nii_big' => l10n.catBhni,
      'nii_small' => l10n.catShni,
      'retail' => l10n.catRetail,
      'employee' => l10n.catEmployeeShort,
      'shareholder' => l10n.catShareholder,
      _ => key,
    };
    // Rupees in crore when the band is known, shares bid when it is not.
    double amount(CategoryRow r) =>
        inCrore ? demandCrore(ipo, r)! : r.bid!.toDouble();
    String figure(double value) =>
        inCrore ? croreLabel(value) : Fmt.number(value);

    final top = rows.where((r) => !r.nested).toList();
    final total = top.fold<double>(0, (sum, r) => sum + amount(r));

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (top.length >= 2) ...[
            Text(l10n.demandShareTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            DemandDonut(
              centre: figure(total),
              centreCaption: l10n.demandTotal,
              slices: [
                for (final r in top)
                  (
                    label: label(r.key),
                    value: amount(r),
                    color: categoryColor(r.key),
                  ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          Text(l10n.bookTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          DemandBars(
            rows: [
              for (final r in rows)
                (
                  label: label(r.key),
                  value: amount(r),
                  figure: figure(amount(r)),
                  nested: r.nested,
                  color: categoryColor(r.key),
                  caption: [
                    l10n.shareCount(Fmt.number(r.bid)),
                    if (r.times != null) Fmt.times(r.times),
                  ].join(' · '),
                ),
            ],
          ),
          if (book.at case final at?) ...[
            const SizedBox(height: 8),
            _Foot(
              book.allExchanges ? l10n.bookFootAll(at) : l10n.bookFootNse(at),
            ),
          ],
          ..._applications(context, rows, label),
        ],
      ),
    );
  }
}

extension on CategoryBookTable {
  /// Applications per category as bars: NSE's count where it gives one,
  /// otherwise the most there could be, marked ≤ and explained beneath.
  List<Widget> _applications(
    BuildContext context,
    List<CategoryRow> rows,
    String Function(String key) label,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final counted = [
      for (final r in rows)
        if (applicationCount(ipo, r) case final c?) (row: r, count: c),
    ];
    if (counted.isEmpty) return const [];
    final anyEstimated = counted.any((e) => e.count.estimated);
    return [
      const SizedBox(height: 18),
      Text(l10n.applicationsTitle, style: theme.textTheme.titleSmall),
      const SizedBox(height: 6),
      DemandBars(
        rows: [
          for (final e in counted)
            (
              label: label(e.row.key),
              value: e.count.count.toDouble(),
              figure: e.count.estimated
                  ? l10n.applicationsUpTo(Fmt.number(e.count.count))
                  : Fmt.number(e.count.count),
              nested: e.row.nested,
              color: categoryColor(e.row.key),
              caption: e.count.estimated ? null : l10n.applicationsReported,
            ),
        ],
      ),
      if (anyEstimated) ...[
        const SizedBox(height: 8),
        _Foot(l10n.applicationsFoot),
      ],
    ];
  }
}

/// Offer documents, opened through the website's route that unpacks NSE's
/// ZIP into a PDF, and the registrar's contact.
class OfferDocumentsCard extends StatelessWidget {
  const OfferDocumentsCard({required this.ipo, super.key});

  final Ipo ipo;

  @override
  Widget build(BuildContext context) {
    final details = ipo.details;
    final hasContact =
        details.registrarContact != null || details.registrarAddress != null;
    if (details.documents.isEmpty && !hasContact) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);

    String label(IpoDocumentKind kind) => switch (kind) {
      IpoDocumentKind.rhp => l10n.docRhp,
      IpoDocumentKind.ratios => l10n.docRatios,
      IpoDocumentKind.anchor => l10n.docAnchor,
      IpoDocumentKind.forms => l10n.docForms,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (details.documents.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SectionCard(
              title: l10n.sectionDocuments,
              child: Column(
                children: [
                  for (final doc in details.documents)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: const Icon(Icons.description_outlined),
                      title: Text(label(doc.kind)),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () => unawaited(
                        DeepLinkHandler.open(
                          context,
                          '/api/doc/${Uri.encodeComponent(ipo.slug)}/${doc.kind.name}',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (hasContact)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SectionCard(
              title: l10n.sectionRegistrarContact,
              child: Column(
                children: [
                  if (ipo.registrar != null)
                    KeyValueRow(
                      label: l10n.labelRegistrar,
                      value: Text(ipo.registrar!),
                    ),
                  if (details.registrarContact case final contact?)
                    KeyValueRow(
                      label: l10n.labelContact,
                      value: SelectableText(contact),
                    ),
                  if (details.registrarAddress case final address?)
                    KeyValueRow(
                      label: l10n.labelAddress,
                      value: SelectableText(address),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A small numeric table: first column a label, the rest right-aligned.
class _Grid extends StatelessWidget {
  const _Grid({required this.header, required this.rows});

  final List<String> header;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final body = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget cell(String text, int column, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Text(
        text,
        textAlign: column == 0 ? TextAlign.start : TextAlign.end,
        style: style,
      ),
    );

    return Table(
      // The amount column gets the most room: "₹10,04,062" must fit on one
      // line on a phone, and the lot count never needs more than three digits.
      columnWidths: const {
        0: FlexColumnWidth(1.45),
        1: FlexColumnWidth(0.6),
        2: FlexColumnWidth(0.9),
        3: FlexColumnWidth(1.25),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      border: TableBorder(
        horizontalInside: BorderSide(color: theme.dividerColor, width: 0.5),
      ),
      children: [
        TableRow(
          children: [
            for (final (i, h) in header.indexed) cell(h, i, style: muted),
          ],
        ),
        for (final row in rows)
          TableRow(
            children: [
              for (final (i, value) in row.indexed) cell(value, i, style: body),
            ],
          ),
      ],
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
