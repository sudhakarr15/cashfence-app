import '../sms_filter/sms_message.dart';
import '../sms_filter/sms_type.dart';
import '../amount_extraction/amount_extractor.dart';
import 'recurring_candidate.dart';
import 'recurring_item.dart';
import 'recurring_type.dart';

class RecurringDetector {
  /// Entry point
  static List<RecurringItem> detect(List<SmsMessage> messages) {
    final grouped = _groupBySender(messages);

    final List<RecurringItem> results = [];

    for (final candidate in grouped) {
      final item = _analyzeCandidate(candidate);
      if (item != null) {
        results.add(item);
      }
    }

    return results;
  }

  /// STEP 1 — Group by sender / merchant
  static List<RecurringCandidate> _groupBySender(
    List<SmsMessage> messages,
  ) {
    final Map<String, List<SmsMessage>> map = {};

    for (final msg in messages) {
      map.putIfAbsent(msg.sender, () => []).add(msg);
    }

    return map.entries
        .map(
          (e) => RecurringCandidate(
            key: e.key,
            messages: e.value,
          ),
        )
        .toList();
  }

  /// STEP 2 — Analyze recurrence pattern
  static RecurringItem? _analyzeCandidate(
    RecurringCandidate candidate,
  ) {
    if (candidate.messages.length < 2) return null;

    // Sort by date
    candidate.messages.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    final intervals = <int>[];

    for (int i = 1; i < candidate.messages.length; i++) {
      final diff = candidate.messages[i]
          .date
          .difference(candidate.messages[i - 1].date)
          .inDays;
      intervals.add(diff);
    }

    final avgInterval =
        intervals.reduce((a, b) => a + b) / intervals.length;

    final lastSms = candidate.messages.last;
    final amount =
        AmountExtractor.extract(lastSms.body) ?? 0.0;

    /// 🔹 SUBSCRIPTION-LIKE (Netflix, Spotify, etc.)
    if (_isMonthly(avgInterval)) {
      return RecurringItem(
        name: candidate.key,
        type: RecurringType.subscription,
        amount: amount,
        cycleDays: 30,
        lastDate: lastSms.date,
        confidence: 0.85,
      );
    }

    /// 🔹 RECHARGE-LIKE (28 / 25 / 56 / 84 days etc.)
    if (_isRechargeCycle(avgInterval)) {
      return RecurringItem(
        name: candidate.key,
        type: RecurringType.recharge,
        amount: amount,
        cycleDays: avgInterval.round(),
        lastDate: lastSms.date,
        confidence: 0.75,
      );
    }

    return null;
  }

  /// Monthly subscriptions (flexible)
  static bool _isMonthly(double days) =>
      days >= 25 && days <= 35;

  /// Mobile recharges (VERY flexible by design)
  static bool _isRechargeCycle(double days) =>
      days >= 20 && days <= 90;
}
