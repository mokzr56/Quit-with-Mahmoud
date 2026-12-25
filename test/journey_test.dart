import 'package:flutter_test/flutter_test.dart';
import 'package:quit_with_mahmoud/journey.dart';

void main() {
  test('past start counts up, future start is negative', () {
    final now = DateTime.utc(2027, 1, 2);
    expect(elapsed(DateTime.utc(2027, 1, 1), now).inHours, 24);
    expect(elapsed(DateTime.utc(2027, 1, 3), now).isNegative, true);
  });
  test('relapse keeps longest streak and removes one day of savings', () {
    final p = {
      'start': '2027-01-01T00:00:00Z',
      'products': {'cigarettes': {'spend': '100'}},
      'relapses': [{'at': '2027-01-09T00:00:00Z', 'product': 'cigarettes'}],
    };
    final now = DateTime.utc(2027, 1, 11);
    expect(longestDays(p, now), 8);
    expect(amount(p, 'spend', now), 900);
  });
}
