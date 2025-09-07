class IndianFormatter {
  /// Format number in Indian currency system
  static String formatCurrency(double amount) {
    if (amount.isNaN || amount.isInfinite) return '₹0';

    int intAmount = amount.toInt();
    String numStr = intAmount.toString();

    if (numStr.length <= 3) return '₹$numStr'; // Less than 1000

    String lastThree = numStr.substring(numStr.length - 3);
    String remaining = numStr.substring(0, numStr.length - 3);

    // Add commas in remaining part in groups of 2 digits
    List<String> parts = [];
    while (remaining.length > 2) {
      parts.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      parts.insert(0, remaining);
    }

    return '₹${parts.join(',')},$lastThree';
  }

  /// Convert amount to words
  static String amountToWords(double amount) {
    if (amount.isNaN || amount.isInfinite) return 'Zero Rupees';

    int intAmount = amount.toInt();
    if (intAmount >= 10000000) {
      int crores = intAmount ~/ 10000000;
      int lakhs = (intAmount % 10000000) ~/ 100000;
      int thousands = (intAmount % 100000) ~/ 1000;
      String words = '$crores Crore';
      if (lakhs > 0) words += ' $lakhs Lakh';
      if (thousands > 0) words += ' $thousands Thousand';
      words += ' Rupees';
      return words;
    } else if (intAmount >= 100000) {
      int lakhs = intAmount ~/ 100000;
      int thousands = (intAmount % 100000) ~/ 1000;
      String words = '$lakhs Lakh';
      if (thousands > 0) words += ' $thousands Thousand';
      words += ' Rupees';
      return words;
    } else if (intAmount >= 1000) {
      int thousands = intAmount ~/ 1000;
      return '$thousands Thousand Rupees';
    } else {
      return '$intAmount Rupees';
    }
  }

  /// Parse currency input
  static double parseCurrency(String input) {
    if (input.isEmpty) return 0.0;
    String cleaned = input.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }
}
