/// Time since [start]; negative when the start date is still ahead.
Duration elapsed(DateTime start, DateTime now) =>
    now.toUtc().difference(start.toUtc());

List<DateTime> relapseTimes(Map p, DateTime now) => [
      for (final r in (p['relapses'] as List? ?? []))
        DateTime.parse(r['at'] as String)
    ]..sort();

/// Start of the current streak: last relapse, else the quit date.
DateTime streakStart(Map p, DateTime now) {
  final r = relapseTimes(p, now);
  return r.isEmpty ? DateTime.parse(p['start'] as String) : r.last;
}

int longestDays(Map p, DateTime now) {
  var from = DateTime.parse(p['start'] as String);
  var best = 0;
  for (final t in [...relapseTimes(p, now), now]) {
    final d = t.difference(from).inDays;
    if (d > best) best = d;
    from = t;
  }
  return best;
}

/// Tobacco-free days for one product: a day with a relapse does not count.
double cleanDays(Map p, String product, DateTime now) {
  final total = elapsed(DateTime.parse(p['start'] as String), now).inSeconds / 86400;
  final used = {
    for (final r in (p['relapses'] as List? ?? []))
      if (r['product'] == product) (r['at'] as String).substring(0, 10)
  }.length;
  return total > used ? total - used : 0;
}

double amount(Map p, String key, DateTime now) {
  var sum = 0.0;
  (p['products'] as Map).forEach((id, v) {
    sum += (double.tryParse('${v[key] ?? ''}') ?? 0) * cleanDays(p, '$id', now);
  });
  return sum;
}
