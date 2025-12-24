import 'ghost_reason.dart';

class GhostExpenseResult {
  final GhostReason reason;
  final int daysSinceLastCharge;

  GhostExpenseResult({
    required this.reason,
    required this.daysSinceLastCharge,
  });

  String get readableReason {
    switch (reason) {
      case GhostReason.noRecentOccurrence:
        return 'No recent charge detected';
      case GhostReason.longIntervalNoUse:
        return 'Not used for a long time';
      case GhostReason.forgottenRecharge:
        return 'Recharge active but likely unused';
    }
  }
}
