class MerchantNormalizer {
  static String normalize(String rawMerchant) {
    final value = rawMerchant.toLowerCase();

    if (value.contains('netflix')) return 'Netflix';
    if (value.contains('spotify')) return 'Spotify';
    if (value.contains('amazon prime')) return 'Amazon Prime';
    if (value.contains('google')) return 'Google';
    if (value.contains('apple')) return 'Apple';
    if (value.contains('airtel')) return 'Airtel';
    if (value.contains('jio')) return 'Jio';

    return rawMerchant.trim();
  }
}
