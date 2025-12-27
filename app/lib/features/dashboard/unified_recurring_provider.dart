import 'package:hive_flutter/hive_flutter.dart';

import '../recurring_detection/recurring_detector.dart';
import '../recurring_detection/recurring_item.dart';
import '../subscriptions/subscription_model.dart';
import 'unified_recurring_item.dart';

class UnifiedRecurringProvider {
  /// Manual + Detected → Unified list
  /// Detected items are READ-ONLY
  static List<UnifiedRecurringItem> build() {
    final List<UnifiedRecurringItem> items = [];

    // ─────────────────────────────
    // 1️⃣ MANUAL SUBSCRIPTIONS
    // ─────────────────────────────
    if (Hive.isBoxOpen('subscriptions')) {
      final box = Hive.box<Subscription>('subscriptions');

      for (final sub in box.values) {
        items.add(
          UnifiedRecurringItem(
            name: sub.name.toString(),
            amount: sub.amount,
            cycleDays: _safeCycleDays(sub),
            lastDate: _safeLastDate(sub),
            source: UnifiedSource.manual,
            isGhost: false, // manual = trusted
            hasPriceChanged: false,
          ),
        );
      }
    }

    // ─────────────────────────────
    // 2️⃣ AUTO-DETECTED (READ-ONLY)
    // ─────────────────────────────
    if (Hive.isBoxOpen('detected_recurring')) {
      final box =
          Hive.box<RecurringItem>('detected_recurring');

      for (final item in box.values) {
        items.add(
          UnifiedRecurringItem(
            name: item.name,
            amount: item.amount,
            cycleDays: item.cycleDays,
            lastDate: item.lastDate,
            source: UnifiedSource.detected,
            isGhost: RecurringDetector.isGhost(item),
            hasPriceChanged: false, // Phase 5.2
          ),
        );
      }
    }

    return items;
  }

  // ─────────────────────────────
  // SAFE FALLBACKS (NO ASSUMPTIONS)
  // ─────────────────────────────

  /// Fallback cycle if model doesn't expose it
  static int _safeCycleDays(Subscription sub) {
    try {
      final dynamic cycle = (sub as dynamic).billingCycle;
      if (cycle != null && cycle.days != null) {
        return cycle.days as int;
      }
    } catch (_) {}

    // Default monthly
    return 30;
  }

  /// Fallback date if model doesn't expose it
  static DateTime _safeLastDate(Subscription sub) {
    try {
      final dynamic date = (sub as dynamic).lastPaidDate;
      if (date is DateTime) {
        return date;
      }
    } catch (_) {}

    // Default: now (safe placeholder)
    return DateTime.now();
  }
}
