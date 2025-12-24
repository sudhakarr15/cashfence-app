import '../sms_filter/sms_message.dart';

class RecurringCandidate {
  final String key; // merchant or sender
  final List<SmsMessage> messages;

  RecurringCandidate({
    required this.key,
    required this.messages,
  });
}
