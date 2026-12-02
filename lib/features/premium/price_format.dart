/// Expresses a yearly store price per month, keeping the store's own currency
/// format: "$49.99" -> "$4.17", "49,99 €" -> "4,17 €", "¥6,800" -> "¥567".
/// Returns null when the price string has no recognisable number.
String? perMonthPriceString(String yearlyPriceString, double yearlyPrice) {
  final match = RegExp(r'\d[\d.,\s]*\d|\d').firstMatch(yearlyPriceString);
  if (match == null) {
    return null;
  }
  final number = match.group(0)!;
  // Only a separator followed by 1-2 digits at the end is a decimal mark;
  // "6,800" (three digits) is a thousands separator.
  final decimalMatch = RegExp(r'[.,](\d{1,2})$').firstMatch(number);
  final perMonth = yearlyPrice / 12;
  final String formatted;
  if (decimalMatch == null) {
    formatted = perMonth.round().toString();
  } else {
    final separator = number[decimalMatch.start];
    formatted = perMonth.toStringAsFixed(2).replaceAll('.', separator);
  }
  return yearlyPriceString.replaceRange(match.start, match.end, formatted);
}
