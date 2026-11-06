import 'package:flutter/foundation.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/news_article.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_local_data_source.dart';
import '../datasources/news_remote_data_source.dart';

/// Website, then publisher, then the copy on the device.
final class NewsRepositoryImpl implements NewsRepository {
  NewsRepositoryImpl({
    required this._remote,
    required this._local,
    required this.publisher,
    required this.publisherUrl,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NewsRemoteDataSource _remote;
  final NewsLocalDataSource _local;
  final String publisher;
  final String publisherUrl;
  final DateTime Function() _clock;

  @override
  Future<Result<NewsFeed>> getNews() async {
    var result = await guard(_remote.fetchFromWebsite);
    if (result is Err) {
      debugPrint('News from the website failed; trying the publisher.');
      result = await guard(_remote.fetchFromPublisher);
    }

    switch (result) {
      case Ok(:final value):
        final now = _clock();
        try {
          await _local.write(value, now);
        } on Object catch (error) {
          debugPrint('Headlines not cached: $error');
        }
        return Ok(_feed(value, now));
      case Err(:final failure):
        final cached = _local.read();
        if (cached == null) return Err(failure);
        return Ok(_feed(cached.articles, cached.savedAt, fromCache: true));
    }
  }

  NewsFeed _feed(
    List<NewsArticle> articles,
    DateTime at, {
    bool fromCache = false,
  }) => NewsFeed(
    articles: articles,
    publisher: publisher,
    publisherUrl: publisherUrl,
    fetchedAt: at,
    fromCache: fromCache,
  );
}
