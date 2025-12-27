import 'insight_signal.dart';

class InsightPrioritizer {
  /// Cleans, sorts, and limits insight signals
  static List<InsightSignal> prioritize(
    List<InsightSignal> signals, {
    int maxInsights = 3,
  }) {
    if (signals.isEmpty) return [];

    // 1️⃣ De-duplicate by InsightType
    final Map<InsightType, InsightSignal> unique = {};

    for (final signal in signals) {
      final existing = unique[signal.type];
      if (existing == null ||
          signal.priority > existing.priority) {
        unique[signal.type] = signal;
      }
    }

    final cleaned = unique.values.toList();

    // 2️⃣ Sort by priority (descending)
    cleaned.sort(
      (a, b) => b.priority.compareTo(a.priority),
    );

    // 3️⃣ Limit number of insights
    if (cleaned.length > maxInsights) {
      return cleaned.sublist(0, maxInsights);
    }

    return cleaned;
  }
}
