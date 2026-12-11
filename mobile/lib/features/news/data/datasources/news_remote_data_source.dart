import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/news_article.dart';
import 'news_parsers.dart';

/// Fetches IPO Investor's own articles from the website's `/api/news`.
class NewsRemoteDataSource {
  const NewsRemoteDataSource(this._dio, {required this.apiUrl});

  final Dio _dio;
  final String apiUrl;

  Future<List<NewsArticle>> fetch() async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(apiUrl);
    } on DioException catch (error) {
      throw mapDioException(error);
    }
    final articles = parseNewsJson(response.data);
    if (articles.isEmpty) {
      throw const ServerException('The website had no articles.');
    }
    return articles;
  }
}
