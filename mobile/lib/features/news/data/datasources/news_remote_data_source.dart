import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/news_article.dart';
import 'news_parsers.dart';

/// Fetches headlines: from the website first, from the publisher only if
/// the website cannot answer.
///
/// The website's `/api/news` is the publisher's feed behind a 15-minute
/// cache, so the publisher's load does not grow with the number of phones.
/// Going to the feed directly is the fallback for an outage, not the path.
class NewsRemoteDataSource {
  const NewsRemoteDataSource(
    this._dio, {
    required this.apiUrl,
    required this.feedUrl,
  });

  final Dio _dio;
  final String apiUrl;
  final String feedUrl;

  /// Identifies the app to the publisher the same way the website does.
  /// Names the product, never a person.
  static const String userAgent =
      'InvestorTracker/1.0 (+https://investor.socialriser.com; contact via site)';

  Future<List<NewsArticle>> fetchFromWebsite() async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(apiUrl);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final articles = parseNewsJson(response.data);
    if (articles.isEmpty) {
      throw const ServerException('The website had no headlines.');
    }
    return articles;
  }

  Future<List<NewsArticle>> fetchFromPublisher() async {
    final Response<String> response;
    try {
      response = await _dio.get<String>(
        feedUrl,
        options: Options(
          responseType: ResponseType.plain,
          headers: {
            'User-Agent': userAgent,
            'Accept': 'application/rss+xml, application/xml, text/xml',
          },
        ),
      );
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final articles = parseRss(response.data ?? '');
    if (articles.isEmpty) {
      throw const ParseException('The feed had no readable headlines.');
    }
    return articles;
  }
}
