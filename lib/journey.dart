/// Time since [start]; negative when the start date is still ahead.
Duration elapsed(DateTime start, DateTime now) =>
    now.toUtc().difference(start.toUtc());
