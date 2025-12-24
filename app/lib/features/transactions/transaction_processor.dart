import 'transaction_model.dart';
import 'merchant_normalizer.dart';
import 'transaction_filter.dart';

class TransactionProcessor {
  /// Process raw transactions into clean, usable transactions
  static List<TransactionModel> process(
    List<TransactionModel> rawTransactions,
  ) {
    final List<TransactionModel> processed = [];

    for (final tx in rawTransactions) {
      // 🔹 Step 1: Normalize merchant
      final normalizedMerchant =
          MerchantNormalizer.normalize(tx.merchant);

      final normalizedTx = TransactionModel(
        id: tx.id,
        rawMessage: tx.rawMessage,
        merchant: normalizedMerchant,
        amount: tx.amount,
        date: tx.date,
        type: tx.type,
      );

      // 🔹 Step 2: Filter noise
      if (TransactionFilter.isNoise(normalizedTx)) {
        continue;
      }

      processed.add(normalizedTx);
    }

    // 🔹 Step 3: Sort by date (oldest → newest)
    processed.sort((a, b) => a.date.compareTo(b.date));

    return processed;
  }
}
