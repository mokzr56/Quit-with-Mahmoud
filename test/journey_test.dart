import 'package:flutter_test/flutter_test.dart';
import 'package:quit_with_mahmoud/journey.dart';

void main() {
  test('past start counts up, future start is negative', () {
    final now = DateTime.utc(2027, 1, 2);
    expect(elapsed(DateTime.utc(2027, 1, 1), now).inHours, 24);
    expect(elapsed(DateTime.utc(2027, 1, 3), now).isNegative, true);
  });
}
