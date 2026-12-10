import 'notification_settings.dart';

/// One alert the scheduler sent — a row of Supabase `notification_events`.
///
/// The wording is the English text stored with the event; the push itself
/// may have been grouped ("3 IPOs close today") or in Hindi.
final class SentAlert {
  const SentAlert({
    required this.key,
    required this.type,
    required this.title,
    required this.body,
    required this.url,
    required this.sentAt,
  });

  /// How many alerts the history shows.
  static const int historySize = 15;

  final String key;
  final NotificationType? type;
  final String title;
  final String body;
  final String url;
  final DateTime? sentAt;

  static SentAlert? fromRow(Map<String, dynamic> row) {
    final key = row['event_key'];
    final title = row['title'];
    if (key is! String || title is! String) return null;
    final typeId = row['type'];
    return SentAlert(
      key: key,
      type: NotificationType.values.where((t) => t.id == typeId).firstOrNull,
      title: title,
      body: row['body'] is String ? row['body'] as String : '',
      url: row['url'] is String ? row['url'] as String : '/',
      sentAt: row['sent_at'] is String
          ? DateTime.tryParse(row['sent_at'] as String)
          : null,
    );
  }
}
