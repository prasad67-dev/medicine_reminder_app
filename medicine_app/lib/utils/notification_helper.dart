import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

int weekdayFromString(String day) {
  switch (day) {
    case "Mon": return DateTime.monday;
    case "Tue": return DateTime.tuesday;
    case "Wed": return DateTime.wednesday;
    case "Thu": return DateTime.thursday;
    case "Fri": return DateTime.friday;
    case "Sat": return DateTime.saturday;
    default: return DateTime.sunday;
  }
}

tz.TZDateTime nextInstanceOfDayAndTime(
    int weekday, TimeOfDay time) {

  final now = tz.TZDateTime.now(tz.local);

  tz.TZDateTime scheduled = tz.TZDateTime(
    tz.local,
    now.year,
    now.month,
    now.day,
    time.hour,
    time.minute,
  );

  while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
  }

  return scheduled;
}
