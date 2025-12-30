class QuietHoursPolicy {
  // Default quiet hours (can be user-configurable later)
  static const int quietStartHour = 23; // 11 PM
  static const int quietEndHour = 6;    // 6 AM

  /// Returns a DateTime adjusted to avoid quiet hours
  static DateTime apply(DateTime scheduled) {
    final hour = scheduled.hour;

    final inQuietHours =
        hour >= quietStartHour || hour < quietEndHour;

    if (!inQuietHours) return scheduled;

    // Move to next allowed time (today or next day at 9:30 AM)
    final nextDay = hour >= quietStartHour
        ? scheduled.add(const Duration(days: 1))
        : scheduled;

    return DateTime(
      nextDay.year,
      nextDay.month,
      nextDay.day,
      9, // 9:30 AM default delivery
      30,
    );
  }
}
