import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../domain/entities/news_article.dart';
import 'news_parsers.dart';

/// The last articles fetched, whole, for reading offline.
class NewsLocalDataSource {
  const NewsLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  ({List<NewsArticle> articles, DateTime savedAt})? read() {
    final raw = _prefs.getString(StorageKeys.cachedNews);
    final millis = _prefs.getInt(StorageKeys.cachedNewsAt);
    if (raw == null || millis == null) return null;
    try {
      final articles = parseNewsJson(jsonDecode(raw));
      if (articles.isEmpty) return null;
      return (
        articles: articles,
        savedAt: DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true),
      );
    } on FormatException {
      return null;
    }
  }

  /// Saved in the website's JSON shape, so one reader handles both.
  Future<void> write(List<NewsArticle> articles, DateTime savedAt) async {
    final body = {
      'articles': [
        for (final article in articles)
          {
            'slug': article.slug,
            'title': article.title,
            'url': article.link,
            'summary': article.summary,
            'body': article.body,
            'image': article.image,
            'card': article.card,
            'aiImage': article.aiImage,
            'company': article.company,
            'ipoSlug': article.ipoSlug,
            'published': article.published?.toIso8601String(),
          },
      ],
    };
    await _prefs.setString(StorageKeys.cachedNews, jsonEncode(body));
    await _prefs.setInt(
      StorageKeys.cachedNewsAt,
      savedAt.toUtc().millisecondsSinceEpoch,
    );
  }
}
