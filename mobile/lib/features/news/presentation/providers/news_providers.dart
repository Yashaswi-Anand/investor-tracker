import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/env.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/result/result.dart';
import '../../../ipo/presentation/providers/ipo_providers.dart';
import '../../data/datasources/news_local_data_source.dart';
import '../../data/datasources/news_remote_data_source.dart';
import '../../data/repositories/news_repository_impl.dart';
import '../../domain/entities/news_article.dart';
import '../../domain/repositories/news_repository.dart';
import '../../domain/usecases/news_matching.dart';

/// Credit shown wherever a headline is.
abstract final class NewsSource {
  static const String publisher = 'The Economic Times';
  static const String publisherUrl =
      'https://economictimes.indiatimes.com/markets/ipos/fpos';
}

final newsRepositoryProvider = Provider<NewsRepository>((ref) {
  // Its own client: no database key may travel to a news server.
  final dio = buildDio();
  ref.onDispose(dio.close);
  return NewsRepositoryImpl(
    remote: NewsRemoteDataSource(
      dio,
      apiUrl: Env.newsApiUrl,
      feedUrl: Env.newsFeedUrl,
    ),
    local: NewsLocalDataSource(ref.watch(sharedPreferencesProvider)),
    publisher: NewsSource.publisher,
    publisherUrl: NewsSource.publisherUrl,
    clock: ref.watch(clockProvider),
  );
});

/// The headlines. Like the IPO list, a failed refresh keeps what is on
/// screen and only an empty screen shows the error.
final newsProvider = AsyncNotifierProvider<NewsController, NewsFeed>(
  NewsController.new,
  retry: noAutoRetry,
);

final class NewsController extends AsyncNotifier<NewsFeed> {
  /// The website caches the feed for 15 minutes; asking more often than
  /// that would only return the same answer.
  static const Duration autoRefresh = Duration(minutes: 15);

  @override
  Future<NewsFeed> build() async {
    final timer = Timer.periodic(autoRefresh, (_) => unawaited(refresh()));
    ref.onDispose(timer.cancel);
    final result = await ref.watch(newsRepositoryProvider).getNews();
    return switch (result) {
      Ok(:final value) => value,
      Err(:final failure) => throw failure,
    };
  }

  Future<Result<NewsFeed>> refresh() async {
    // From an error with nothing on screen, show the spinner again so a
    // Retry tap visibly does something.
    if (!state.hasValue) state = const AsyncLoading();
    final result = await ref.read(newsRepositoryProvider).getNews();
    if (!ref.mounted) return result;
    switch (result) {
      case Ok(:final value):
        state = AsyncData(value);
      case Err(:final failure):
        if (!state.hasValue) state = AsyncError(failure, StackTrace.current);
    }
    return result;
  }
}

/// Live issues with stories, most covered first.
final companiesInNewsProvider = Provider<List<CompanyNews>>((ref) {
  final articles = ref.watch(newsProvider).value?.articles;
  if (articles == null || articles.isEmpty) return const [];
  return companiesInTheNews(articles, ref.watch(sortedIposProvider));
});

/// Which company the news list is narrowed to (by slug), or null for all.
final newsCompanyFilterProvider = NotifierProvider<NewsCompanyFilter, String?>(
  NewsCompanyFilter.new,
);

final class NewsCompanyFilter extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? slug) => state = state == slug ? null : slug;
}

/// The headlines on screen, after the company filter.
final visibleNewsProvider = Provider<List<NewsArticle>>((ref) {
  final articles = ref.watch(newsProvider).value?.articles ?? const [];
  final slug = ref.watch(newsCompanyFilterProvider);
  if (slug == null) return articles;
  final company = ref
      .watch(companiesInNewsProvider)
      .where((company) => company.ipo.slug == slug)
      .firstOrNull;
  // The chosen company dropped out of the news since: show everything
  // rather than an empty list with a filter nobody can see.
  return company?.articles ?? articles;
});
