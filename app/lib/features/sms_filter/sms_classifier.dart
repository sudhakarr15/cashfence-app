import 'sms_message.dart';
import 'sms_type.dart';

class SmsClassifier {
  static SmsType classify(SmsMessage sms) {
    final text = sms.body.toLowerCase();

    // ❌ OTP
    if (_isOtp(text)) return SmsType.otp;

    // 🔹 Recharge (mobile)
    if (_isRecharge(text)) return SmsType.recharge;

    // 🔹 Data add-on (one time)
    if (_isDataAddon(text)) return SmsType.dataAddon;

    // 🔹 Subscription / recurring payment
    if (_isSubscription(text)) return SmsType.subscription;

    // 🔹 Bank transaction
    if (_isBankTransaction(text)) return SmsType.bankTransaction;

    return SmsType.unknown;
  }

  static bool _isOtp(String text) {
    return text.contains('otp') ||
        text.contains('one time password') ||
        RegExp(r'\b\d{4,6}\b').hasMatch(text);
  }

  static bool _isRecharge(String text) {
    return text.contains('recharge') ||
        text.contains('validity') ||
        text.contains('unlimited') ||
        text.contains('plan activated');
  }

  static bool _isDataAddon(String text) {
    return text.contains('data add') ||
        text.contains('1gb') ||
        text.contains('2gb') ||
        text.contains('data pack');
  }

  static bool _isSubscription(String text) {
    return text.contains('subscription') ||
        text.contains('renewed') ||
        text.contains('auto-debit') ||
        text.contains('autopay');
  }

  static bool _isBankTransaction(String text) {
    return text.contains('debited') ||
        text.contains('spent') ||
        text.contains('transaction') ||
        text.contains('rs.') ||
        text.contains('₹');
  }
}
