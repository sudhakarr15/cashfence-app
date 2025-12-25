import '../sms_filter/sms_message.dart';
import '../amount_extraction/amount_extractor.dart';
import 'recurring_candidate.dart';
import 'recurring_item.dart';
import 'recurring_type.dart';

class RecurringDetector {
  static const int minOccurrences = 3;
  static const int allowedVarianceDays = 2;
  static const double maxAmountChange = 100.0;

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

  /// STEP 2 — Analyze recurrence
  static RecurringItem? _analyzeCandidate(
    RecurringCandidate candidate,
  ) {
    if (candidate.messages.length < minOccurrences) return null;

    candidate.messages.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    /// ---- Interval Stability ----
    final intervals = <int>[];

    for (int i = 1; i < candidate.messages.length; i++) {
      final diff = candidate.messages[i]
          .date
          .difference(candidate.messages[i - 1].date)
          .inDays
          .abs();
      intervals.add(diff);
    }

    final stableInterval = _findStableInterval(intervals);
    if (stableInterval == null) return null;

    /// ---- Amount Stability ----
    final amounts = candidate.messages
        .map((m) => AmountExtractor.extract(m.body) ?? 0.0)
        .where((a) => a > 0)
        .toList();

    if (!_isAmountStable(amounts)) return null;

    final lastSms = candidate.messages.last;
    final lastAmount =
        AmountExtractor.extract(lastSms.body) ?? 0.0;

    final isSubscription = _isMonthly(stableInterval);
    final isRecharge = _isRechargeCycle(stableInterval);

    if (!isSubscription && !isRecharge) return null;

    final confidence = _calculateConfidence(
      isSubscription: isSubscription,
      occurrences: candidate.messages.length,
      intervalCount: intervals.length,
    );

    return RecurringItem(
      name: candidate.key,
      type: isSubscription
          ? RecurringType.subscription
          : RecurringType.recharge,
      amount: lastAmount,
      cycleDays: stableInterval,
      lastDate: lastSms.date,
      confidence: confidence,
    );
  }

  /// 🔹 REVIEW BUCKET (LOGIC ONLY)
  static ReviewBucket reviewBucket(double confidence) {
    if (confidence >= 0.90) {
      return ReviewBucket.high;
    } else if (confidence >= 0.75) {
      return ReviewBucket.medium;
    } else {
      return ReviewBucket.low;
    }
  }

  /// Confidence scoring logic
  static double _calculateConfidence({
    required bool isSubscription,
    required int occurrences,
    required int intervalCount,
  }) {
    double score = isSubscription ? 0.75 : 0.70;

    if (intervalCount >= 2) {
      score += 0.10;
    }

    if (occurrences >= 5) {
      score += 0.05;
    }

    score += 0.05; // amount stability

    return score.clamp(0.0, 0.99);
  }

  /// Finds a dominant stable interval (± variance)
  static int? _findStableInterval(List<int> intervals) {
    if (intervals.isEmpty) return null;

    int bestInterval = intervals.first;
    int bestScore = 0;

    for (final base in intervals) {
      int score = 0;

      for (final actual in intervals) {
        if ((actual - base).abs() <= allowedVarianceDays) {
          score++;
        }
      }

      if (score > bestScore) {
        bestScore = score;
        bestInterval = base;
      }
    }

    if (bestScore >= intervals.length - 1) {
      return bestInterval;
    }

    return null;
  }

  /// Reject if amount changes by more than ₹100
  static bool _isAmountStable(List<double> amounts) {
    if (amounts.length < 2) return true;

    final base = amounts.first;

    for (final amt in amounts) {
      if ((amt - base).abs() > maxAmountChange) {
        return false;
      }
    }

    return true;
  }

  static bool _isMonthly(int days) =>
      days >= 25 && days <= 35;

  static bool _isRechargeCycle(int days) =>
      days >= 20 && days <= 90;
}

/// 🔹 Review tiers (logic-only, UI-safe)
enum ReviewBucket { high, medium, low }
