import 'package:flutter/material.dart';

import 'add_subscription_screen.dart';
import 'subscription_model.dart';
import 'subscription_store.dart';

import '../transactions/mock_transactions.dart';
import '../transactions/transaction_processor.dart';

import '../detection/recurring_detector.dart';
import '../detection/billing_cycle_classifier.dart';
import '../detection/ghost_detector.dart';
import '../detection/price_change_detector.dart';

import '../recurring_ui/recurring_item_mapper.dart';
import '../recurring_ui/recurring_item_type.dart';
import '../recurring_ui/recurring_item_view_model.dart';

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  final SubscriptionStore _store = SubscriptionStore();

  Future<void> _refresh() async {
    setState(() {});
  }

  Future<void> _confirmDelete(Subscription sub) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete subscription?'),
        content: Text('Are you sure you want to delete "${sub.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _store.deleteSubscription(sub.id);
      _refresh();
    }
  }

  Color _indicatorColor(int daysLeft) {
    if (daysLeft <= 3) return Colors.red;
    if (daysLeft <= 7) return Colors.orange;
    return Colors.green;
  }

  // 🔹 PHASE 5: Load detected recharges (mock → real later)
  List<RecurringItemViewModel> _loadDetectedRecharges() {
    final processed =
        TransactionProcessor.process(mockTransactions);

    final detected =
        RecurringDetector.detect(processed);

    return detected
        .map((expense) {
          final classified =
              BillingCycleClassifier.classify(expense);

          final ghost =
              GhostDetector.detect(classified);

          final priceChange =
              PriceChangeDetector.detect(expense);

          return RecurringItemMapper.map(
            expense: classified,
            ghost: ghost,
            priceChange: priceChange,
          );
        })
        .where(
          (item) => item.type == RecurringItemType.mobileRecharge,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final detectedRecharges = _loadDetectedRecharges();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscriptions'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddSubscriptionScreen(),
            ),
          );
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Subscription>>(
        future: _store.getAllSubscriptions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          final subs = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              /// 🔹 MANUAL SUBSCRIPTIONS
              if (subs.isNotEmpty) ...[
                const _SectionHeader('Your Subscriptions'),
                ...subs.map(
                  (sub) => _SubscriptionCard(
                    subscription: sub,
                    indicatorColor: _indicatorColor(sub.daysLeft),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AddSubscriptionScreen(subscription: sub),
                        ),
                      );
                      _refresh();
                    },
                    onLongPress: () => _confirmDelete(sub),
                  ),
                ),
              ],

              /// 🔹 DETECTED RECHARGES
              if (detectedRecharges.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _SectionHeader('Detected Mobile Recharges'),
                ...detectedRecharges.map(
                  (item) => _DetectedRechargeCard(item),
                ),
              ],

              if (subs.isEmpty && detectedRecharges.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: Text(
                      'No recurring expenses yet.\nTap + to add one.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 🔹 SECTION HEADER
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// 🔹 EXISTING PREMIUM CARD (UNCHANGED)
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
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subscription.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${subscription.cycle == BillingCycle.monthly ? 'Monthly' : 'Yearly'} • ₹${subscription.amount}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Renews in ${subscription.daysLeft} days',
                    style: TextStyle(
                      color: indicatorColor,
                      fontWeight: FontWeight.w500,
                    ),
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

/// 🔹 DETECTED RECHARGE CARD
class _DetectedRechargeCard extends StatelessWidget {
  final RecurringItemViewModel item;

  const _DetectedRechargeCard(this.item);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.phone_android),
        title: Text(item.title),
        subtitle: Text(item.cycleLabel),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${item.amount.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (item.isGhost)
              const Text(
                'Possibly unused',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
