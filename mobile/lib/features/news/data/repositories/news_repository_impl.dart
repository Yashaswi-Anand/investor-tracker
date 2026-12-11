import 'package:flutter/foundation.dart';

import '../../../../core/result/result.dart';
import '../../domain/entities/news_article.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_local_data_source.dart';
import '../datasources/news_remote_data_source.dart';

/// The website, then the copy on the device.
final class NewsRepositoryImpl implements NewsRepository {
  NewsRepositoryImpl({
    required this._remote,
    required this._local,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final NewsRemoteDataSource _remote;
  final NewsLocalDataSource _local;
  final DateTime Function() _clock;

  @override
  Future<Result<NewsFeed>> getNews() async {
    final result = await guard(_remote.fetch);
    switch (result) {
      case Ok(:final value):
        final now = _clock();
        try {
          await _local.write(value, now);
        } on Object catch (error) {
          debugPrint('Articles not cached: $error');
        }
        return Ok(NewsFeed(articles: value, fetchedAt: now));
      case Err(:final failure):
        final cached = _local.read();
        if (cached == null) return Err(failure);
        return Ok(
          NewsFeed(
            articles: cached.articles,
            fetchedAt: cached.savedAt,
            fromCache: true,
          ),
        );
    }
  }
}
