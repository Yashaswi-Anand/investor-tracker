import 'dart:convert';

import '../../../../core/errors/app_exception.dart';

/// Lenient readers for a config document written by hand in an admin panel.
///
/// The rule throughout: one bad field costs that field, never the whole
/// document. A banner with a mistyped date is dropped; the other banners,
/// the theme and the maintenance switch still arrive.

/// Decodes a config document, or throws [ParseException].
Map<String, dynamic> decodeConfigJson(String raw) {
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } on FormatException catch (error) {
    throw ParseException('Config is not valid JSON: ${error.message}');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ParseException('Config must be a JSON object.');
  }
  return decoded;
}

/// [value] parsed by [fromJson], or null if it is missing or malformed.
T? readObject<T>(Object? value, T Function(Map<String, dynamic>) fromJson) {
  if (value is! Map<String, dynamic>) return null;
  try {
    return fromJson(value);
  } on Object {
    return null;
  }
}

/// Every element of [value] that parses; malformed ones are skipped.
List<T> readList<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) {
  if (raw is! List<Object?>) return const [];
  return [for (final item in raw) ?readObject(item, fromJson)];
}

String? readString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int readInt(Object? value, {required int fallback}) => switch (value) {
  final int number => number,
  final double number => number.round(),
  final String text => int.tryParse(text.trim()) ?? fallback,
  _ => fallback,
};

/// Only true boolean values; "yes", 1 and the like are ignored rather than
/// guessed at, because a guessed maintenance switch takes the app down.
Map<String, bool> readBoolMap(Object? raw) {
  if (raw is! Map<String, dynamic>) return const {};
  return {
    for (final MapEntry(:key, :value) in raw.entries)
      if (value is bool) key: value,
  };
}

/// Language code → key → text, keeping only string values.
Map<String, Map<String, String>> readTexts(Object? raw) {
  if (raw is! Map<String, dynamic>) return const {};
  return {
    for (final MapEntry(key: language, value: entries) in raw.entries)
      if (entries is Map<String, dynamic>)
        language: {
          for (final MapEntry(:key, :value) in entries.entries)
            if (value is String) key: value,
        },
  };
}

/// Banner priority: a number, or a number written as a string.
int readPriority(Object? value) => readInt(value, fallback: 100);
