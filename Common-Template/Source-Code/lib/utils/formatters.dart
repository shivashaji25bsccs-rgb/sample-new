/// Formatting helpers for currency and pet details.
class Formatters {
  Formatters._();

  static String currency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  static String wholeCurrency(double amount) {
    return '\$${amount.toStringAsFixed(0)}';
  }

  static String petAge(int years) {
    return years == 1 ? '1 yr' : '$years yrs';
  }
}
