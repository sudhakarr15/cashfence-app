import 'package:hive/hive.dart';

import 'subscription_model.dart';

class SubscriptionStore {
  static const String _boxName = 'subscriptions';

  /// Open box (safe to call multiple times)
  Future<Box<Subscription>> _openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox<Subscription>(_boxName);
    }
    return Hive.box<Subscription>(_boxName);
  }

  /// Get all subscriptions
  Future<List<Subscription>> getAllSubscriptions() async {
    final box = await _openBox();
    return box.values.toList();
  }

  /// Add new subscription
  Future<void> addSubscription(Subscription subscription) async {
    final box = await _openBox();
    await box.put(subscription.id, subscription);
  }

  /// Update existing subscription
  Future<void> updateSubscription(Subscription subscription) async {
    final box = await _openBox();

    if (!box.containsKey(subscription.id)) {
      throw Exception('Subscription not found');
    }

    subscription.markUpdated();
    await box.put(subscription.id, subscription);
  }

  /// Delete subscription by id
  Future<void> deleteSubscription(String subscriptionId) async {
    final box = await _openBox();
    await box.delete(subscriptionId);
  }

  /// Get single subscription (optional utility)
  Future<Subscription?> getById(String id) async {
    final box = await _openBox();
    return box.get(id);
  }

  /// Clear all (for debugging / future reset)
  Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}
