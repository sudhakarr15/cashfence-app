import 'transaction_model.dart';

final mockTransactions = [
  TransactionModel(
    id: '1',
    rawMessage:
        'Your account has been debited INR 499 for NETFLIX subscription',
    merchant: 'NETFLIX',
    amount: 499,
    date: DateTime.now().subtract(const Duration(days: 30)),
    type: TransactionType.debit,
  ),
  TransactionModel(
    id: '2',
    rawMessage:
        'Your account has been debited INR 499 for NETFLIX subscription',
    merchant: 'NETFLIX',
    amount: 499,
    date: DateTime.now(),
    type: TransactionType.debit,
  ),
  TransactionModel(
    id: '3',
    rawMessage:
        'Debit of INR 1499 for AMAZON PRIME membership',
    merchant: 'AMAZON PRIME',
    amount: 1499,
    date: DateTime.now().subtract(const Duration(days: 365)),
    type: TransactionType.debit,
  ),
  TransactionModel(
    id: '4',
    rawMessage:
        'OTP 123456 for transaction',
    merchant: 'BANK',
    amount: 0,
    date: DateTime.now(),
    type: TransactionType.credit,
  ),
];
