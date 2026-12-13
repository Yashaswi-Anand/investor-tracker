/// The key facts in an article paragraph: rupee amounts and price bands,
/// dates, percentages and subscription multiples. Found in the paragraph's
/// own words, never added, so a highlight can only repeat what the story
/// already says. The website does the same (web/lib/highlight.js).
library;

const _month =
    r'(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|June?|July?|'
    r'Aug(?:ust)?|Sep(?:t(?:ember)?)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)';
const _num = r'\d[\d,]*(?:\.\d+)?';
const _money = '(?:Rs\\.?|INR|₹)\\s?$_num';
const _unit = r'(?:\s?(?:lakh|crore|cr|billion|million|bn)\b)?';

final _pattern = RegExp(
  [
    // Rs 104 to Rs 110 / Rs 104-110 / Rs 3,700 crore
    '$_money(?:\\s?(?:-|–|to)\\s?(?:(?:Rs\\.?|₹)\\s?)?$_num)?$_unit',
    // December 17 / 17 December / Dec 17, 2026
    '\\b$_month\\s\\d{1,2}(?:,\\s?\\d{4})?\\b',
    '\\b\\d{1,2}\\s$_month\\b(?:\\s\\d{4})?',
    // 12.5 per cent / 20% / 3.2 times / 12x
    '\\b$_num\\s?(?:%|per\\s?cent\\b|percent\\b)',
    '\\b$_num\\s?(?:times\\b|x\\b)',
  ].join('|'),
  caseSensitive: false,
);

/// One piece of a paragraph; [key] when it is a fact to highlight.
typedef TextPart = ({String text, bool key});

List<TextPart> splitHighlights(String text) {
  final parts = <TextPart>[];
  var last = 0;
  for (final match in _pattern.allMatches(text)) {
    if (match.start > last) {
      parts.add((text: text.substring(last, match.start), key: false));
    }
    parts.add((text: match[0]!, key: true));
    last = match.end;
  }
  if (last < text.length) parts.add((text: text.substring(last), key: false));
  return parts;
}
