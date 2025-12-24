import 'transaction_model.dart';

class TransactionFilter {
  static bool isNoise(TransactionModel tx) {
    final msg = tx.rawMessage.toLowerCase();

    // Ignore OTPs
    if (msg.contains('otp')) return true;

    // Ignore promos
    if (msg.contains('offer') || msg.contains('discount')) return true;

    // Only debit transactions matter
    if (tx.type != TransactionType.debit) return true;

    // Amount sanity
    if (tx.amount <= 0) return true;

    return false;
  }
}
