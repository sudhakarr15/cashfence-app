enum InsightType {
  ghostSubscription,
  highCostSubscription,
  tooManySubscriptions,
  rechargeHeavyUsage,
}

class InsightSignal {
  final InsightType type;
  final String message;
  final int priority; // higher = more important

  InsightSignal({
    required this.type,
    required this.message,
    required this.priority,
  });
}
