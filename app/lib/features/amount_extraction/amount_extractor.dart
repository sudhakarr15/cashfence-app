class AmountExtractor {
  static double? extract(String text) {
    final patterns = [
      RegExp(r'₹\s?(\d{1,6})'),
      RegExp(r'Rs\.?\s?(\d{1,6})'),
      RegExp(r'INR\s?(\d{1,6})'),
      RegExp(r'paid\s?(\d{1,6})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return double.tryParse(match.group(1)!);
      }
    }

    return null;
  }
}
