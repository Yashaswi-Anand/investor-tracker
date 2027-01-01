import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../../app_config/presentation/providers/display_providers.dart';
import '../../data/datasources/ipo_local_data_source.dart';
import '../../data/datasources/ipo_remote_data_source.dart';
import '../../data/live_quote.dart';
import '../../data/repositories/ipo_repository_impl.dart';
import '../../domain/entities/ipo.dart';
import '../../domain/repositories/ipo_repository.dart';
import '../../domain/usecases/gmp_series.dart';
import '../../domain/usecases/ipo_list_rules.dart';

final ipoRepositoryProvider = Provider<IpoRepository>(
  (ref) => IpoRepositoryImpl(
    remote: IpoRemoteDataSource(ref.watch(supabaseDioProvider)),
    local: IpoLocalDataSource(ref.watch(sharedPreferencesProvider)),
    clock: ref.watch(clockProvider),
  ),
);

/// Today in India. Changes at IST midnight, through [nowProvider].
final istTodayProvider = Provider<CalendarDate>(
  (ref) => CalendarDate.istOf(ref.watch(nowProvider)),
);

/// The IPO list, refreshed on pull and every few minutes while watched.
///
/// A failed refresh keeps what is on screen rather than replacing it with
/// an error: the reader still has the last list, and a snackbar says why it
/// did not update.
final ipoListProvider =
    AsyncNotifierProvider<IpoListController, IpoListSnapshot>(
      IpoListController.new,
      retry: noAutoRetry,
    );

final class IpoListController extends AsyncNotifier<IpoListSnapshot> {
  /// The scraper writes every two hours; five minutes is fresh enough for
  /// someone watching a live issue and cheap for the database.
  static const Duration autoRefresh = Duration(minutes: 5);

  @override
  Future<IpoListSnapshot> build() async {
    final timer = Timer.periodic(autoRefresh, (_) => unawaited(refresh()));
    ref.onDispose(timer.cancel);
    final result = await ref.watch(ipoRepositoryProvider).getIpos();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  /// Returns the result so a pull-to-refresh can report a failure.
  Future<Result<IpoListSnapshot>> refresh() async {
    // From an error with nothing on screen, show the spinner again so a
    // Retry tap visibly does something.
    if (!state.hasValue) state = const AsyncLoading();
    final result = await ref.read(ipoRepositoryProvider).getIpos();
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(value);
      case Err(:final failure):
        // Only an empty screen shows the error; a list on screen stays.
        if (!state.hasValue) state = AsyncError(failure, StackTrace.current);
    }
    unawaited(ref.read(gmpTrendsProvider.notifier).reload());
    return result;
  }
}

/// The list in the site's order, or empty while loading. IPOs the site
/// owner has hidden are left out here, so every list, carousel, summary and
/// news filter built on this one leaves them out too.
final sortedIposProvider = Provider<List<Ipo>>((ref) {
  final snapshot = ref.watch(ipoListProvider).value;
  if (snapshot == null) return const [];
  final hidden = ref.watch(hiddenIpoSlugsProvider);
  final visible = hidden.isEmpty
      ? snapshot.ipos
      : [
          for (final ipo in snapshot.ipos)
            if (!hidden.contains(ipo.slug)) ipo,
        ];
  return const SortIpos()(visible, ref.watch(istTodayProvider));
});

/// Day-over-day GMP change and sparkline per IPO. Optional decoration: a
/// failure here leaves the list without arrows, never without data.
final gmpTrendsProvider =
    NotifierProvider<GmpTrendsController, Map<String, GmpTrend>>(
      GmpTrendsController.new,
    );

final class GmpTrendsController extends Notifier<Map<String, GmpTrend>> {
  @override
  Map<String, GmpTrend> build() {
    unawaited(Future.microtask(reload));
    return const {};
  }

  Future<void> reload() async {
    // GMP is off in this build: nothing would draw the trend, so the
    // readings are not asked for.
    if (!ref.read(gmpFeatureProvider)) return;
    final result = await ref
        .read(ipoRepositoryProvider)
        .getRecentGmpSnapshots();
    if (!ref.mounted) return;
    if (result case Ok(:final value)) state = gmpTrends(value);
  }
}

final ipoFilterProvider = NotifierProvider<IpoFilterController, IpoFilter>(
  IpoFilterController.new,
);

final class IpoFilterController extends Notifier<IpoFilter> {
  @override
  IpoFilter build() => const IpoFilter();

  /// Just this status (null for every status), as Home's shortcuts ask.
  void setStatus(IpoStatus? status) =>
      state = state.copyWith(statuses: {?status});

  /// Applies the filter sheet's choices, keeping the search and sort.
  void applySheet(IpoFilter draft) => state = state.withSheetOf(draft);

  /// Takes one sheet filter off, from its chip under the toolbar.
  void removeStatus(IpoStatus status) =>
      state = state.copyWith(statuses: {...state.statuses}..remove(status));

  void removeBoard(IpoBoard board) =>
      state = state.copyWith(boards: {...state.boards}..remove(board));

  void clearPeriod() => state = state.copyWith(period: IpoPeriod.all);

  void clearClosingToday() => state = state.copyWith(closingToday: false);

  void setQuery(String query) => state = state.copyWith(query: query);

  void setSort(IpoSort sort) => state = state.copyWith(sort: sort);

  void reset() => state = const IpoFilter();
}

/// The filter as it is applied: the reader's choice, except that a GMP
/// sort reads as the live order while the site owner has GMP hidden — so a
/// sort chosen before the switch was flipped cannot keep ordering by GMP.
final appliedIpoFilterProvider = Provider<IpoFilter>((ref) {
  final filter = ref.watch(ipoFilterProvider);
  return ref.watch(hideGmpIpoListProvider) ? filter.withoutGmp() : filter;
});

final filteredIposProvider = Provider<FilteredIpos>(
  (ref) => const FilterIpos()(
    ref.watch(sortedIposProvider),
    ref.watch(appliedIpoFilterProvider),
    ref.watch(istTodayProvider),
  ),
);

/// Home's carousel slides: open and upcoming issues only. Ranked by GMP, or
/// by [CarouselIpos] while GMP is hidden.
final hotIposProvider = Provider<List<Ipo>>((ref) {
  final ipos = ref.watch(sortedIposProvider);
  return ref.watch(hideGmpCarouselProvider)
      ? const CarouselIpos()(ipos)
      : const HotIpos()(ipos);
});

/// Bidding over, allotment today or later. Recomputed at IST midnight.
final upcomingAllotmentsProvider = Provider<List<Ipo>>(
  (ref) => const UpcomingAllotments()(
    ref.watch(sortedIposProvider),
    ref.watch(istTodayProvider),
  ),
);

/// Home's "Recently listed" cards.
final recentlyListedProvider = Provider<List<Ipo>>(
  (ref) => const RecentlyListed()(ref.watch(sortedIposProvider)),
);

/// Home's carousel while nothing is open or upcoming: the newest few of
/// [recentlyListedProvider], so the top of the screen is not left empty.
final listedSlidesProvider = Provider<List<Ipo>>(
  (ref) => ref.watch(hotIposProvider).isEmpty
      ? ref.watch(recentlyListedProvider).take(4).toList()
      : const [],
);

final marketSummaryProvider = Provider<MarketSummary>(
  (ref) => MarketSummary.of(ref.watch(sortedIposProvider)),
);

/// One IPO with its full detail. Released when its screen closes.
final ipoDetailProvider = FutureProvider.autoDispose.family<Ipo, String>((
  ref,
  slug,
) async {
  final result = await ref.watch(ipoRepositoryProvider).getIpo(slug);
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
});

/// The list row for [slug], so a detail screen can draw its header
/// instantly while the full row loads.
final ipoPreviewProvider = Provider.autoDispose.family<Ipo?, String>(
  (ref, slug) => ref
      .watch(ipoListProvider)
      .value
      ?.ipos
      .where((ipo) => ipo.slug == slug)
      .firstOrNull,
);

final gmpHistoryProvider = FutureProvider.autoDispose
    .family<List<DailyGmp>, String>((ref, slug) async {
      final result = await ref.watch(ipoRepositoryProvider).getGmpHistory(slug);
      return switch (result) {
        Ok(:final value) => dailyGmpSeries(value),
        Err(:final failure) => throw failure,
      };
    });

final subscriptionHistoryProvider = FutureProvider.autoDispose
    .family<List<SubscriptionPoint>, String>((ref, slug) async {
      final result = await ref
          .watch(ipoRepositoryProvider)
          .getSubscriptionHistory(slug);
      return switch (result) {
        Ok(:final value) => value,
        Err(:final failure) => throw failure,
      };
    });

/// Whether listed issues fetch a live price. Off in widget tests.
final liveQuotesEnabledProvider = Provider<bool>((ref) => true);

final liveQuoteSourceProvider = Provider<LiveQuoteSource>((ref) {
  // Our own website, with no database key on the request.
  final dio = buildDio(baseUrl: Env.websiteUrl);
  ref.onDispose(dio.close);
  return LiveQuoteSource(dio);
});

/// A listed issue's live price, asked for again every 30 seconds while
/// the market trades and the app is in front; null when there is none.
/// Leaving the page disposes it, and the polling with it.
final liveQuoteProvider = FutureProvider.autoDispose.family<LiveQuote?, String>(
  (ref, symbol) async {
    if (!ref.watch(liveQuotesEnabledProvider)) return null;
    final quote = await ref.watch(liveQuoteSourceProvider).fetch(symbol);
    if (quote != null && quote.phase.trading) {
      Timer? timer;
      void schedule() {
        timer = Timer(const Duration(seconds: 30), () {
          final state = WidgetsBinding.instance.lifecycleState;
          if (state == null || state == AppLifecycleState.resumed) {
            ref.invalidateSelf();
          } else {
            schedule();
          }
        });
      }

      schedule();
      ref.onDispose(() => timer?.cancel());
    }
    return quote;
  },
  retry: noAutoRetry,
);
