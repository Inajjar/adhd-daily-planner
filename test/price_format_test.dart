import 'package:adhd_daily_planner/features/premium/price_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('per-month price keeps the store currency format', () {
    expect(perMonthPriceString(r'$49.99', 49.99), r'$4.17');
    expect(perMonthPriceString(r'$39.99', 39.99), r'$3.33');
    expect(perMonthPriceString('49,99 €', 49.99), '4,17 €');
    expect(perMonthPriceString('€49,99', 49.99), '€4,17');
    expect(perMonthPriceString('£44.99', 44.99), '£3.75');
  });

  test('currencies without decimals stay without decimals', () {
    expect(perMonthPriceString('¥6,800', 6800), '¥567');
    expect(perMonthPriceString('₩69,000', 69000), '₩5750');
  });

  test('returns null when there is no number', () {
    expect(perMonthPriceString('Unavailable', 0), isNull);
  });
}
