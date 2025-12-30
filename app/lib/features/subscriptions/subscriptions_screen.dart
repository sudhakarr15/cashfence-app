import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'add_subscription_screen.dart';
import 'subscription_model.dart';
import 'subscription_store.dart';

import '../recurring_detection/recurring_item.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState
    extends State<SubscriptionsScreen> {
  final SubscriptionStore _store = SubscriptionStore();

  static const _ignoredBox = 'ignored_detected';
  static const _snoozedBox = 'snoozed_detected';
  static const _defaultSnoozeDays = 30;

  Future<void> _refresh() async {
    setState(() {});
  }

  // ─────────────────────────────
  // 🔹 IGNORE / SNOOZE HELPERS
  // ─────────────────────────────

  Future<void> _ignoreDetected(RecurringItem item) async {
    final ignored = await Hive.openBox<String>(_ignoredBox);
    await ignored.put(item.name, item.name);
    await _removeFromDetected(item);
  }

  Future<void> _snoozeDetected(RecurringItem item) async {
    final snoozed = await Hive.openBox<int>(_snoozedBox);
    final until = DateTime.now()
        .add(const Duration(days: _defaultSnoozeDays))
        .millisecondsSinceEpoch;

    await snoozed.put(item.name, until);
    await _removeFromDetected(item);
  }

  bool _isSnoozed(String name) {
    if (!Hive.isBoxOpen(_snoozedBox)) return false;
    final box = Hive.box<int>(_snoozedBox);

    final until = box.get(name);
    if (until == null) return false;

    return DateTime.now().millisecondsSinceEpoch < until;
  }

  Future<void> _removeFromDetected(RecurringItem item) async {
    final detected =
        Hive.box<RecurringItem>('detected_recurring');

    final key = detected.keys.firstWhere(
      (k) => detected.get(k)?.name == item.name,
      orElse: () => null,
    );

    if (key != null) {
      await detected.delete(key);
    }

    _refresh();
  }

  // ─────────────────────────────
  // 🔹 ADD DETECTED → MANUAL
  // ─────────────────────────────
  Future<void> _addDetectedToManual(
    RecurringItem item,
  ) async {
    final cycle =
        (item.cycleDays >= 25 && item.cycleDays <= 35)
            ? BillingCycle.monthly
            : BillingCycle.yearly;

    final subscription = Subscription(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: item.name,
      amount: item.amount,
      cycle: cycle,
      startDate: item.lastDate,
    );

    await _store.addSubscription(subscription);
    await _removeFromDetected(item);
  }

  // ─────────────────────────────
  // 🔹 REVIEW BOTTOM SHEET
  // ─────────────────────────────
  void _showDetectedReviewSheet(
    BuildContext context,
    RecurringItem item,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child:
                    Icon(Icons.drag_handle, color: Colors.grey),
              ),
              const SizedBox(height: 12),

              Text(
                item.name,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                '₹${item.amount.toStringAsFixed(0)} • '
                '${item.cycleDays} days cycle',
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 6),

              Text(
                'Confidence ${(item.confidence * 100).round()}%',
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _addDetectedToManual(item);
                  },
                  child: const Text('Add to subscriptions'),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _snoozeDetected(item);
                  },
                  child: const Text('Snooze for 30 days'),
                ),
              ),

              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _ignoreDetected(item);
                  },
                  child: const Text(
                    'Ignore',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _indicatorColor(int daysLeft) {
    if (daysLeft <= 3) return Colors.red;
    if (daysLeft <= 7) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final detected = Hive.box<RecurringItem>('detected_recurring')
        .values
        .where((item) => !_isSnoozed(item.name))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Subscriptions')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddSubscriptionScreen(),
            ),
          );
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Subscription>>(
        future: _store.getAllSubscriptions(),
        builder: (context, snapshot) {
          final subs = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              if (detected.isNotEmpty) ...[
                const _SectionHeader(
                    'Detected subscriptions'),
                ...detected.map(
                  (item) => Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading:
                          const Icon(Icons.auto_awesome),
                      title: Text(item.name),
                      subtitle: Text(
                        '₹${item.amount.toStringAsFixed(0)} • '
                        '${item.cycleDays} days • '
                        'Confidence ${(item.confidence * 100).round()}%',
                      ),
                      trailing:
                          const Chip(label: Text('Detected')),
                      onTap: () =>
                          _showDetectedReviewSheet(context, item),
                    ),
                  ),
                ),
              ],

              if (subs.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _SectionHeader(
                    'Your subscriptions'),
                ...subs.map(
                  (sub) => _SubscriptionCard(
                    subscription: sub,
                    indicatorColor:
                        _indicatorColor(sub.daysLeft),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddSubscriptionScreen(
                                  subscription: sub),
                        ),
                      );
                      _refresh();
                    },
                    onLongPress: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete subscription?'),
                          content: Text(
                              'Are you sure you want to delete "${sub.name}"?'),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, true),
                              child: const Text('Delete',
                                  style:
                                      TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await _store.deleteSubscription(sub.id);
                        _refresh();
                      }
                    },
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// ─────────────────────────────
/// 🔹 SECTION HEADER
/// ─────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// ─────────────────────────────
/// 🔹 MANUAL SUBSCRIPTION CARD
/// ─────────────────────────────
class _SubscriptionCard extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final Color indicatorColor;

  const _SubscriptionCard({
    required this.subscription,
    required this.onTap,
    required this.onLongPress,
    required this.indicatorColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FF),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 60,
              decoration: BoxDecoration(
                color: indicatorColor,
                borderRadius:
                    BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    subscription.name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${subscription.cycle == BillingCycle.monthly ? 'Monthly' : 'Yearly'} • ₹${subscription.amount}',
                    style:
                        const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Renews in ${subscription.daysLeft} days',
                    style: TextStyle(
                        color: indicatorColor,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
