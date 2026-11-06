import '../../../../core/result/result.dart';
import '../entities/news_article.dart';

/// IPO headlines.
abstract interface class NewsRepository {
  /// The latest headlines, newest first. Offline, the last copy saved on
  /// the device, marked [NewsFeed.fromCache].
  Future<Result<NewsFeed>> getNews();
}
