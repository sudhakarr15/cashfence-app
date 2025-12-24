enum TransactionType {
  debit,
  credit,
}

class TransactionModel {
  final String id;
  final String rawMessage;
  final String merchant;
  final double amount;
  final DateTime date;
  final TransactionType type;

  TransactionModel({
    required this.id,
    required this.rawMessage,
    required this.merchant,
    required this.amount,
    required this.date,
    required this.type,
  });

  @override
  String toString() {
    return 'Transaction($merchant, ₹$amount, ${date.toIso8601String()})';
  }
}
