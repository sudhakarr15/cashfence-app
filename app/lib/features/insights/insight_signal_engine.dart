import '../dashboard/unified_recurring_item.dart';
import '../dashboard/upcoming_payments_engine.dart';
import 'insight_signal.dart';

class InsightSignalEngine {
  static List<InsightSignal> generate(
    List<UnifiedRecurringItem> items,
    UpcomingPaymentsResult payments,
  ) {
    final List<InsightSignal> signals = [];

    final activeItems =
        items.where((i) => !i.isGhost).toList();
    final ghostItems =
        items.where((i) => i.isGhost).toList();

    // ─────────────────────────────
    // 1️⃣ Ghost subscriptions
    // ─────────────────────────────
    if (ghostItems.isNotEmpty) {
      signals.add(
        InsightSignal(
          type: InsightType.ghostSubscription,
          message:
              '${ghostItems.length} subscriptions may have stopped renewing.',
          priority: 100,
        ),
      );
    }

    // ─────────────────────────────
    // 2️⃣ High-cost subscription
    // ─────────────────────────────
    if (activeItems.isNotEmpty) {
      final highest = activeItems.reduce(
        (a, b) => a.amount > b.amount ? a : b,
      );

      if (highest.amount >= 500) {
        signals.add(
          InsightSignal(
            type: InsightType.highCostSubscription,
            message:
                '${highest.name} is costing you ₹${highest.amount.toStringAsFixed(0)} per cycle.',
            priority: 80,
          ),
        );
      }
    }

    // ─────────────────────────────
    // 3️⃣ Too many subscriptions
    // ─────────────────────────────
    if (activeItems.length >= 6) {
      signals.add(
        InsightSignal(
          type: InsightType.tooManySubscriptions,
          message:
              'You have ${activeItems.length} active subscriptions. Consider reviewing unused ones.',
          priority: 60,
        ),
      );
    }

    // ─────────────────────────────
    // 4️⃣ Recharge-heavy usage
    // ─────────────────────────────
    final rechargeCount = activeItems
        .where((i) => i.source.name == 'detected')
        .length;

    if (rechargeCount >= 3) {
      signals.add(
        InsightSignal(
          type: InsightType.rechargeHeavyUsage,
          message:
              'You have multiple recurring recharges. A long-term plan may save money.',
          priority: 40,
        ),
      );
    }

    return signals;
  }
}
