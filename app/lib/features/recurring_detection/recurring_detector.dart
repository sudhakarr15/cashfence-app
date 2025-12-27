import 'package:hive_flutter/hive_flutter.dart';

import '../sms_filter/sms_message.dart';
import '../amount_extraction/amount_extractor.dart';
import 'recurring_candidate.dart';
import 'recurring_item.dart';
import 'recurring_type.dart';

class RecurringDetector {
  static const int minOccurrences = 3;
  static const int allowedVarianceDays = 2;
  static const double maxAmountChange = 100.0;

  /// Snooze defaults
  static const int defaultSnoozeDays = 30;
  static const String snoozeBoxName = 'recurring_snooze';

  /// Entry point
  static List<RecurringItem> detect(List<SmsMessage> messages) {
    final grouped = _groupBySender(messages);

    final List<RecurringItem> results = [];

    for (final candidate in grouped) {
      // ⛔ Skip snoozed merchants
      if (isSnoozed(candidate.key)) continue;

      final item = _analyzeCandidate(candidate);
      if (item == null) continue;

      // ⛔ Skip duplicates
      if (isDuplicate(item)) continue;

      results.add(item);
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

  // ─────────────────────────────────────────────
  // 4.3.2 — AUTO-ADD DECISION RULES
  // ─────────────────────────────────────────────

  static AutoAddDecision autoAddDecision(double confidence) {
    if (confidence >= 0.90) return AutoAddDecision.autoAdd;
    if (confidence >= 0.75) return AutoAddDecision.review;
    return AutoAddDecision.ignore;
  }

  // ─────────────────────────────────────────────
  // 4.3.3 — SNOOZE / IGNORE MEMORY
  // ─────────────────────────────────────────────

  static Future<void> snoozeMerchant(
    String merchant, {
    int days = defaultSnoozeDays,
  }) async {
    final box = await Hive.openBox<int>(snoozeBoxName);
    final until =
        DateTime.now().add(Duration(days: days)).millisecondsSinceEpoch;
    await box.put(merchant, until);
  }

  static bool isSnoozed(String merchant) {
    if (!Hive.isBoxOpen(snoozeBoxName)) return false;

    final box = Hive.box<int>(snoozeBoxName);
    final untilEpoch = box.get(merchant);
    if (untilEpoch == null) return false;

    return DateTime.now().millisecondsSinceEpoch < untilEpoch;
  }

  static Future<void> clearSnooze(String merchant) async {
    final box = await Hive.openBox<int>(snoozeBoxName);
    await box.delete(merchant);
  }

  // ─────────────────────────────────────────────
  // 4.3.4 — DUPLICATE PROTECTION
  // ─────────────────────────────────────────────

  static bool isDuplicate(RecurringItem item) {
    if (!Hive.isBoxOpen('subscriptions')) return false;

    final box = Hive.box('subscriptions');

    for (final sub in box.values) {
      if (_matchesExisting(sub, item)) {
        return true;
      }
    }
    return false;
  }

  static bool _matchesExisting(
    dynamic sub,
    RecurringItem item,
  ) {
    final sameMerchant =
        sub.name.toString().toLowerCase() ==
        item.name.toLowerCase();

    final amountClose =
        (sub.amount - item.amount).abs() <= maxAmountChange;

    final sameCycleType =
        (item.type == RecurringType.subscription &&
            sub.billingCycle.name == 'monthly') ||
        (item.type == RecurringType.recharge &&
            sub.billingCycle.name != 'monthly');

    return sameMerchant && amountClose && sameCycleType;
  }

  // ─────────────────────────────────────────────
  // 4.3.5 — GHOST SUBSCRIPTION DETECTION
  // ─────────────────────────────────────────────

  static bool isGhost(RecurringItem item) {
    final now = DateTime.now();

    final expectedNext =
        item.lastDate.add(Duration(days: item.cycleDays));

    final ghostThreshold =
        expectedNext.add(Duration(days: item.cycleDays));

    return now.isAfter(ghostThreshold);
  }

  // ─────────────────────────────────────────────
  // 4.3.6 — PRICE CHANGE DETECTION
  // ─────────────────────────────────────────────

  static bool hasPriceChanged(RecurringCandidate candidate) {
    final amounts = candidate.messages
        .map((m) => AmountExtractor.extract(m.body) ?? 0.0)
        .where((a) => a > 0)
        .toList();

    if (amounts.length < 2) return false;

    amounts.sort();

    final median = amounts[amounts.length ~/ 2];
    final last = amounts.last;

    return (last - median).abs() > maxAmountChange;
  }

  // ─────────────────────────────────────────────
  // 🟢 PHASE 5.1.4.4 — PERSIST DETECTED ITEMS
  // ─────────────────────────────────────────────

  static Future<void> persistDetectedItems(
    List<RecurringItem> items,
  ) async {
    final box =
        Hive.box<RecurringItem>('detected_recurring');

    for (final item in items) {
      final key = item.name.toLowerCase();
      await box.put(key, item);
    }
  }

  // ─────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────

  static double _calculateConfidence({
    required bool isSubscription,
    required int occurrences,
    required int intervalCount,
  }) {
    double score = isSubscription ? 0.75 : 0.70;
    if (intervalCount >= 2) score += 0.10;
    if (occurrences >= 5) score += 0.05;
    score += 0.05;
    return score.clamp(0.0, 0.99);
  }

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

    if (bestScore >= intervals.length - 1) return bestInterval;
    return null;
  }

  static bool _isAmountStable(List<double> amounts) {
    if (amounts.length < 2) return true;
    final base = amounts.first;
    for (final amt in amounts) {
      if ((amt - base).abs() > maxAmountChange) return false;
    }
    return true;
  }

  static bool _isMonthly(int days) => days >= 25 && days <= 35;
  static bool _isRechargeCycle(int days) => days >= 20 && days <= 90;
}

/// Auto-add decision outcomes
enum AutoAddDecision {
  autoAdd,
  review,
  ignore,
}
