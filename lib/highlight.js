/**
 * The key facts in an article paragraph: rupee amounts and price bands,
 * dates, percentages and subscription multiples. Found in the paragraph's
 * own words, never added, so a highlight can only repeat what the story
 * already says. The app does the same (mobile .../news/domain/highlight.dart).
 *
 * splitHighlights("Opens on December 17 at Rs 104 to Rs 110") ->
 *   [{text: "Opens on ", key: false}, {text: "December 17", key: true}, ...]
 */

const MONTH =
  "(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|June?|July?|Aug(?:ust)?|" +
  "Sep(?:t(?:ember)?)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)";
const NUM = "\\d[\\d,]*(?:\\.\\d+)?";
const MONEY = `(?:Rs\\.?|INR|₹)\\s?${NUM}`;
const UNIT = "(?:\\s?(?:lakh|crore|cr|billion|million|bn)\\b)?";

const PATTERN = new RegExp(
  [
    // Rs 104 to Rs 110 / Rs 104-110 / Rs 3,700 crore
    `${MONEY}(?:\\s?(?:-|–|to)\\s?(?:(?:Rs\\.?|₹)\\s?)?${NUM})?${UNIT}`,
    // December 17 / 17 December / Dec 17, 2026
    `\\b${MONTH}\\s\\d{1,2}(?:,\\s?\\d{4})?\\b`,
    `\\b\\d{1,2}\\s${MONTH}\\b(?:\\s\\d{4})?`,
    // 12.5 per cent / 20% / 3.2 times / 12x
    `\\b${NUM}\\s?(?:%|per\\s?cent\\b|percent\\b)`,
    `\\b${NUM}\\s?(?:times\\b|x\\b)`,
  ].join("|"),
  "gi",
);

export function splitHighlights(text) {
  const parts = [];
  let last = 0;
  for (const match of String(text || "").matchAll(PATTERN)) {
    if (match.index > last) parts.push({ text: text.slice(last, match.index), key: false });
    parts.push({ text: match[0], key: true });
    last = match.index + match[0].length;
  }
  if (last < String(text || "").length) parts.push({ text: text.slice(last), key: false });
  return parts;
}
